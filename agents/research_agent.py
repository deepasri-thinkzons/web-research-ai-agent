import json
import os
import re
from typing import TypedDict
from urllib.parse import urlparse

import httpx
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_google_genai import ChatGoogleGenerativeAI
from langchain_google_genai.chat_models import (
    ChatGoogleGenerativeAIError,
    GoogleAPIError,
    GoogleAuthenticationError,
    GoogleInvalidRequestError,
    GoogleModelNotFoundError,
    GooglePermissionDeniedError,
    GoogleRateLimitError,
)
from langgraph.graph import StateGraph, START, END
from tools.web_search import search_web


DEFAULT_GEMINI_MODEL = "gemini-2.5-flash"
MAX_SEARCH_ATTEMPTS = 3
GEMINI_TIMEOUT_SECONDS = 60.0
GEMINI_MAX_RETRIES = 2


class GeminiServiceError(RuntimeError):
    """User-friendly error raised when a Gemini API call fails."""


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


def _extract_text_content(content) -> str:
    """Normalize a LangChain AIMessage content payload into a plain string."""
    if content is None:
        return ""

    if isinstance(content, str):
        return content.strip()

    if isinstance(content, list):
        parts = []
        for item in content:
            if isinstance(item, str):
                parts.append(item)
            elif isinstance(item, dict):
                item_type = item.get("type")
                if item_type == "thinking":
                    continue
                if "text" in item and item["text"]:
                    parts.append(str(item["text"]))
        return "\n".join(parts).strip()

    return str(content).strip()


def _strip_json_fences(raw_text: str) -> str:
    """Remove optional markdown code fences around JSON output."""
    cleaned = raw_text.strip()
    fence_match = re.match(r"^```(?:json)?\s*\n?(.*?)\n?```$", cleaned, flags=re.DOTALL | re.IGNORECASE)
    if fence_match:
        return fence_match.group(1).strip()
    return cleaned


def ask_gemini(
    prompt: str,
    system_prompt: str,
    google_api_key: str,
    model_name: str = DEFAULT_GEMINI_MODEL,
    json_mode: bool = False,
) -> str:
    """Invoke Google Gemini via ChatGoogleGenerativeAI and return normalized text."""
    api_key = (google_api_key or "").strip()
    if not api_key:
        raise GeminiServiceError("GOOGLE_API_KEY is missing or empty.")

    target_model = (model_name or DEFAULT_GEMINI_MODEL).strip()
    llm_kwargs = {
        "model": target_model,
        "google_api_key": api_key,
        "temperature": 0.2,
        "timeout": GEMINI_TIMEOUT_SECONDS,
        "max_retries": GEMINI_MAX_RETRIES,
    }
    if json_mode:
        llm_kwargs["response_mime_type"] = "application/json"

    llm = ChatGoogleGenerativeAI(
    model="gemini-3.5-flash-lite",
    google_api_key=google_api_key,
)
    messages = [
        SystemMessage(content=system_prompt),
        HumanMessage(content=prompt),
    ]

    try:
        response = llm.invoke(messages)
    except (GoogleAuthenticationError, GooglePermissionDeniedError) as error:
        raise GeminiServiceError(
            "Gemini API authentication failed. Please check your GOOGLE_API_KEY."
        ) from error
    except GoogleRateLimitError as error:
        raise GeminiServiceError(
            "Gemini API quota or rate limit exceeded. Please wait a moment and try again."
        ) from error
    except GoogleModelNotFoundError as error:
        raise GeminiServiceError(
            f"Gemini model '{target_model}' was not found or is unavailable."
        ) from error
    except GoogleInvalidRequestError as error:
        raise GeminiServiceError(
            f"Gemini rejected the request: {error}"
        ) from error
    except GoogleAPIError as error:
        raise GeminiServiceError(
            "Gemini service encountered a temporary server error. Please try again shortly."
        ) from error
    except ChatGoogleGenerativeAIError as error:
        raise GeminiServiceError(f"Gemini API error: {error}") from error
    except (TimeoutError, httpx.TimeoutException) as error:
        raise GeminiServiceError(
            "Gemini API request timed out. Please try again."
        ) from error
    except (httpx.HTTPError, OSError) as error:
        raise GeminiServiceError(
            f"Network error while contacting Gemini API: {error}"
        ) from error

    content = _extract_text_content(getattr(response, "content", None))
    if not content:
        raise GeminiServiceError("Gemini returned an empty response.")

    if json_mode:
        return _strip_json_fences(content)

    return content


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


def build_research_graph(
    tavily_api_key,
    google_api_key=None,
    model_name=DEFAULT_GEMINI_MODEL,
    report_style="Combined",
):
    resolved_google_key = (google_api_key or os.getenv("GOOGLE_API_KEY") or "").strip()
    if not resolved_google_key:
        raise GeminiServiceError("GOOGLE_API_KEY is missing or empty.")

    resolved_tavily_key = (tavily_api_key or "").strip()
    if not resolved_tavily_key:
        raise ValueError("TAVILY_API_KEY is missing or empty.")

    # NODE 1: Search the web using Tavily
    def web_search_node(state):
        attempt = state.get("attempt", 0) + 1
        search_query = state.get("search_query") or state["query"]

        results = search_web(
            search_query,
            resolved_tavily_key,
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

    # NODE 2: Ask Gemini whether the search results are relevant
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

        raw = ask_gemini(
            prompt,
            "You are a strict research relevance evaluator. "
            "Judge the evidence, not just matching keywords. "
            "Return valid JSON only.",
            google_api_key=resolved_google_key,
            model_name=model_name,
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

        raw = ask_gemini(
            prompt,
            "You are a research analyst. Extract five accurate, "
            "question-specific findings from the supplied evidence. "
            "Return valid JSON only.",
            google_api_key=resolved_google_key,
            model_name=model_name,
            json_mode=True
        )

        try:
            data = json.loads(raw)
            highlights = data.get("highlights", [])
        except (json.JSONDecodeError, TypeError, ValueError):
            raise GeminiServiceError("Gemini could not generate valid research highlights.")

        if not isinstance(highlights, list) or len(highlights) != 5:
            raise GeminiServiceError("Gemini must return exactly five research highlights.")

        highlights = [
            str(item).strip()
            for item in highlights
            if str(item).strip()
        ]

        if len(highlights) != 5:
            raise GeminiServiceError("Five valid research highlights were not returned.")

        return {
            "research_highlights": highlights,
            "status": "Research highlights generated"
        }

    # NODE 4: Generate the research report using Gemini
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
                "Use this structure: Executive summary; Background and scope; "
                "Key definitions; Evidence and findings (table); Detailed analysis; "
                "Applications; Limitations; Conclusion; Sources consulted. Explain concepts fully."
            ),
            "Conclusive": (
                "Use this structure: Direct answer; Decisive findings (3–5 bullets); "
                "Conclusion; Recommended next step; Evidence gaps. Keep it concise."
            ),
            "Analytical": (
                "Use this structure: Question and criteria; Evidence reviewed; "
                "Patterns and interpretation; Strengths and weaknesses; Implications; "
                "Evidence gaps; Conclusion. Clearly separate evidence from interpretation."
            ),
            "Combined": (
                "Combine detailed explanation with critical analysis. "
                "Include the background, major findings, comparisons, "
                "practical applications, limitations and a clear conclusion."
            ),
            "Comparative": (
                "Compare the relevant options or viewpoints. Use this structure: "
                "Executive summary; Comparison criteria; Side-by-side comparison table; "
                "Where each option performs best; Trade-offs; Recommendation; Limitations."
            ),
            "Executive Brief": (
                "Write for a time-poor decision maker. Use this structure: "
                "Decision required; Recommendation; Why now; Key evidence (3 bullets); "
                "Risks and mitigations; Next steps; Confidence and caveats. Target 400 words."
            ),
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

Write a polished, evidence-based Markdown report with a structure tailored to the selected style above. Start with one meaningful H1 title. Include the five research highlights where they fit naturally. Highlight key decisions and findings in bold. Use tables when they make comparisons or evidence easier to scan. Adapt length and depth to the selected style. Never invent facts or statistics; clearly identify uncertainty and evidence gaps. Do not add inline citations, footnotes, source URLs, or a references section because the application presents retrieved sources separately.

Return clean Markdown text.
"""

        report = ask_gemini(
            prompt,
            "You are a professional web research analyst. "
            "Write clear, accurate, evidence-based reports. "
            "Distinguish facts from uncertainty.",
            google_api_key=resolved_google_key,
            model_name=model_name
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

