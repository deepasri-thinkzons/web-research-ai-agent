import json
import requests
from typing import TypedDict
from urllib.parse import urlparse

from langgraph.graph import StateGraph, START, END
from tools.web_search import search_web


OLLAMA_URL = "http://localhost:11434/api/chat"
MAX_SEARCH_ATTEMPTS = 3


class ResearchState(TypedDict, total=False):
    query: str
    search_query: str
    attempt: int
    search_results: list
    sources: list
    domains: list
    is_relevant: bool
    relevance_reason: str
    refined_query: str
    research_highlights: list
    report_style: str
    report: str
    status: str


def ask_ollama(prompt, system_prompt, model_name, json_mode=False):
    payload = {
        "model": model_name,
        "stream": False,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": prompt}
        ],
        "options": {"temperature": 0.2}
    }

    if json_mode:
        payload["format"] = "json"

    response = requests.post(
        OLLAMA_URL,
        json=payload,
        timeout=300
    )
    response.raise_for_status()

    content = response.json().get("message", {}).get("content", "")
    if not content.strip():
        raise RuntimeError("Ollama returned an empty response.")

    return content.strip()


def extract_domains(results):
    domains = []

    for item in results:
        url = item.get("url", "")
        try:
            domain = urlparse(url).netloc.lower()
            if domain.startswith("www."):
                domain = domain[4:]
            if domain and domain not in domains:
                domains.append(domain)
        except Exception:
            continue

    return domains


def build_research_graph(tavily_api_key, model_name="gemma3:1b", report_style="Combined"):

    # NODE 1: Search the web using Tavily
    def web_search_node(state):
        attempt = state.get("attempt", 0) + 1
        search_query = state.get("search_query") or state["query"]

        results = search_web(
            search_query,
            tavily_api_key,
            max_results=5
        )

        if not results:
            raise RuntimeError("Tavily returned no search results.")

        sources = [
            {
                "title": item.get("title", "Untitled"),
                "url": item.get("url", ""),
                "score": item.get("score", 0)
            }
            for item in results
        ]

        return {
            "attempt": attempt,
            "search_results": results,
            "sources": sources,
            "domains": extract_domains(results),
            "status": "Search completed"
        }

    # NODE 2: Ask Ollama whether the search results are relevant
    def relevance_node(state):
        query = state["query"]

        evidence = "\n\n".join(
            [
                f"Title: {item.get('title', '')}\n"
                f"Content: {item.get('content', '')}"
                for item in state.get("search_results", [])
            ]
        )

        prompt = f"""
Original research question:
{query}

Current search query:
{state.get('search_query', query)}

Search evidence:
{evidence}

Evaluate whether these search results provide useful evidence
for answering the original research question.

Return JSON with exactly these keys:
relevant: true or false
reason: short explanation
refined_query: a better Tavily search query if the results are
not relevant; otherwise an empty string.
"""

        raw = ask_ollama(
            prompt,
            "You are a strict research relevance evaluator. "
            "Judge the evidence, not just matching keywords. "
            "Return valid JSON only.",
            model_name,
            json_mode=True
        )

        try:
            decision = json.loads(raw)
            relevant = bool(decision.get("relevant", False))
            reason = str(decision.get("reason", "No reason provided"))
            refined_query = str(decision.get("refined_query", "")).strip()
        except (json.JSONDecodeError, TypeError, ValueError):
            # If the classifier response is malformed, continue to report
            # generation instead of creating an endless search loop.
            relevant = True
            reason = "Could not parse relevance response; proceeding with available evidence."
            refined_query = ""

        return {
            "is_relevant": relevant,
            "relevance_reason": reason,
            "refined_query": refined_query,
            "search_query": refined_query if not relevant and refined_query else state.get("search_query", query),
            "status": "Relevance evaluated"
        }

    # ROUTER: Decide whether to search again or generate the report
    def route_after_relevance(state):
        if (
            not state.get("is_relevant", False)
            and state.get("attempt", 0) < MAX_SEARCH_ATTEMPTS
            and state.get("refined_query", "").strip()
        ):
            return "retry_search"

        return "generate_highlights"


    # NODE 3: Generate five question-specific research highlights
    def highlights_node(state):
        query = state["query"]
        results = state.get("search_results", [])

        evidence = "\n\n".join(
            [
                f"Source: {item.get('title', 'Untitled')}\n"
                f"Content: {item.get('content', '')}"
                for item in results
            ]
        )

        prompt = f"""
Original research question:
{query}

Retrieved evidence:
{evidence}

Generate exactly FIVE short, informative research highlights.

Requirements:
- Every highlight must relate directly to the research question.
- Use the retrieved evidence, not general assumptions.
- Each highlight must be one concise sentence.
- Include important facts, discoveries, applications or findings.
- Avoid generic headings and repeated points.
- Do not invent facts or statistics.

Return valid JSON only:
{{"highlights": ["Point 1", "Point 2", "Point 3", "Point 4", "Point 5"]}}
"""

        raw = ask_ollama(
            prompt,
            "You are a research analyst. Extract five accurate, "
            "question-specific findings from the supplied evidence. "
            "Return valid JSON only.",
            model_name,
            json_mode=True
        )

        try:
            data = json.loads(raw)
            highlights = data.get("highlights", [])
        except (json.JSONDecodeError, TypeError, ValueError):
            raise RuntimeError("Gemma could not generate valid research highlights.")

        if not isinstance(highlights, list) or len(highlights) != 5:
            raise RuntimeError("Gemma must return exactly five research highlights.")

        highlights = [
            str(item).strip()
            for item in highlights
            if str(item).strip()
        ]

        if len(highlights) != 5:
            raise RuntimeError("Five valid research highlights were not returned.")

        return {
            "research_highlights": highlights,
            "status": "Research highlights generated"
        }

    # NODE 3: Generate the research report using Ollama
    def synthesis_node(state):
        query = state["query"]
        results = state.get("search_results", [])

        context = "\n\n".join(
            [
                f"Source information: {item.get('title', 'Untitled')}\n"
                f"Content: {item.get('content', '')}"
                for item in results
            ]
        )

        highlight_context = "\n".join(
            f"- {item}"
            for item in state.get("research_highlights", [])
        )

        evidence_note = ""
        if not state.get("is_relevant", True):
            evidence_note = (
                "\nWARNING: The relevance evaluator did not find "
                "strongly relevant evidence after the available "
                "search attempts. Clearly disclose this limitation."
            )

        style_instructions = {
            "Detailed": (
                "Create a comprehensive report. Explain the background, "
                "important concepts, findings, practical applications, "
                "examples and limitations. Use clear headings and sufficient explanation."
            ),
            "Conclusive": (
                "Create a concise report. Focus on directly answering "
                "the research question, the most important findings, "
                "the final conclusion and essential recommendations. "
                "Avoid unnecessary background and repetition."
            ),
            "Analytical": (
                "Create a critical analytical report. Examine the evidence, "
                "compare findings or viewpoints, identify patterns, strengths, "
                "weaknesses, implications and information gaps. "
                "Distinguish evidence from interpretation."
            ),
            "Combined": (
                "Combine detailed explanation with critical analysis. "
                "Include the background, major findings, comparisons, "
                "practical applications, limitations and a clear conclusion."
            )
        }

        selected_style = state.get("report_style", report_style)
        if selected_style not in style_instructions:
            selected_style = "Combined"

        style_instruction = style_instructions[selected_style]

        prompt = f"""
Research question:
{query}

Selected reporting style:
{selected_style}

Style instructions:
{style_instruction}

Retrieved web evidence:
{context}

Research highlights:
{highlight_context}

{evidence_note}

Write a natural, ChatGPT-style research response in Markdown. Do not use citations or add a references section.

STRUCTURE AND ALIGNMENT:

- Start with a meaningful title.
- Answer the research question directly in the opening.
- Use relevant headings and subheadings based on the topic.
- Explain ideas through clear, connected paragraphs.
- Use bullet points for important findings.
- Use numbered lists for processes or sequences.
- Use comparison tables only when genuinely useful.
- Highlight important terms and findings in bold.
- Maintain a logical flow between topics.
- Adapt the report length and depth to the selected style.
- Avoid repetitive content and unnecessary headings.
- Do not force a fixed numbered report structure.
- Do not include inline citations, citation numbers or footnotes.
- Do not generate a References, Sources or Bibliography section.
- Do not include source URLs in the report.
- Present the explanation as a smooth, self-contained answer.
- Never invent facts or statistics.
- Clearly explain uncertainty and information gaps.

The result must read like a well-organized ChatGPT answer,
not a rigid academic report template.

Return clean Markdown text.
"""

        report = ask_ollama(
            prompt,
            "You are a professional web research analyst. "
            "Write clear, accurate, evidence-based reports. "
            "Distinguish facts from uncertainty.",
            model_name
        )

        return {
            "report": report,
            "status": "Report generated"
        }

    workflow = StateGraph(ResearchState)

    workflow.add_node("web_search", web_search_node)
    workflow.add_node("relevance_check", relevance_node)
    workflow.add_node("generate_highlights", highlights_node)
    workflow.add_node("synthesize_report", synthesis_node)

    workflow.add_edge(START, "web_search")
    workflow.add_edge("web_search", "relevance_check")

    workflow.add_conditional_edges(
        "relevance_check",
        route_after_relevance,
        {
            "retry_search": "web_search",
            "generate_highlights": "generate_highlights"
        }
    )

    workflow.add_edge("generate_highlights", "synthesize_report")
    workflow.add_edge("synthesize_report", END)

    return workflow.compile()

