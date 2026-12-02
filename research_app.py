import html
import json
import requests
import streamlit as st

from agents.research_agent import build_research_graph


# --------------------------------------------------
# PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="Web Research AI Agent",
    page_icon="🔎",
    layout="wide"
)


# --------------------------------------------------
# KID-FRIENDLY WORKFLOW DESIGN
# --------------------------------------------------







def render_workflow(placeholder, statuses, state=None, decision=None, reason=""):
    """Display five real research findings after Gemma generates them."""

    state = state or {}

    with placeholder.container():
        highlights = state.get("research_highlights", [])

        if highlights:
            st.subheader("Research Highlights")

            for index, point in enumerate(highlights, 1):
                st.markdown(f"**{index}.** {point}")

        elif statuses.get("highlights") == "active":
            st.info("Analyzing the retrieved evidence and preparing five research highlights...")

        elif statuses.get("search") in ("active", "retry"):
            st.caption("Searching for information related to your research question...")

        elif statuses.get("relevance") == "active":
            st.caption("Checking the relevance of retrieved information...")



# MAIN PAGE
# --------------------------------------------------

st.title("🔎 Web Research AI Agent")

st.caption(
    "Your AI research assistant uses Tavily, LangGraph, "
    "Ollama and Gemma to explore a topic and create a report."
)

st.markdown(
    "### 🚀 Let's start a research adventure!"
)


# --------------------------------------------------
# RESEARCH QUESTION FORM
# --------------------------------------------------

with st.container(border=True):

    st.subheader("💡 What would you like to discover?")

    with st.form("research_form"):

        query = st.text_area(
            "Enter your research question",
            placeholder=(
                "Example: How does artificial intelligence "
                "help robots understand the world?"
            ),
            height=100
        )

        button_col, progress_col = st.columns([1, 2])

        with button_col:
            submitted = st.form_submit_button(
                "Start AI Research",
                type="primary",
                use_container_width=True
            )

        with progress_col:
            progress_slot = st.empty()



# --------------------------------------------------
# WORKFLOW DISPLAY - BELOW SEARCH BUTTON
# --------------------------------------------------

workflow_placeholder = st.empty()

initial_statuses = {
    "query": "pending",
    "search": "pending",
    "relevance": "pending",
    "synthesis": "pending",
    "response": "pending"
}

initial_state = {
    "query": "Waiting for your question",
    "search_query": "Not started",
    "attempt": 0,
    "search_results": [],
    "sources": [],
    "domains": []
}




# --------------------------------------------------
# RUN LIVE LANGGRAPH WORKFLOW
# --------------------------------------------------

if submitted:

    if not query.strip():

        st.warning("Please enter a research question first.")

    else:

        try:

            tavily_key = st.secrets["TAVILY_API_KEY"]

            model = "gemma3:1b"

            graph = build_research_graph(
                tavily_api_key=tavily_key,
                model_name=model
            )

            state = {
                "query": query.strip(),
                "search_query": query.strip(),
                "attempt": 0
            }

            statuses = {
                "query": "done",
                "search": "active",
                "relevance": "pending",
                "highlights": "pending",
                "synthesis": "pending",
                "response": "pending"
            }

            decision = None
            reason = ""

            progress_area = st.empty()
            progress_slot.progress(0, text="Starting research")

            render_workflow(
                workflow_placeholder,
                statuses,
                state,
                decision,
                reason
            )

            progress_area.info(
                "🚀 Your AI research adventure has started!"
            )

            with st.spinner(
                "Your AI team is working. Please wait..."
            ):

                for update in graph.stream(
                    state,
                    stream_mode="updates"
                ):

                    for node_name, node_data in update.items():

                        state.update(node_data)

                        if node_name == "web_search":

                            statuses["search"] = "done"
                            statuses["relevance"] = "active"
                            progress_slot.progress(20, text="Web search completed")

                            progress_area.info(
                                "🌍 Tavily found web information. "
                                "Gemma is checking the results now."
                            )

                        elif node_name == "relevance_check":

                            decision = state.get("is_relevant")
                            reason = state.get(
                                "relevance_reason",
                                ""
                            )

                            statuses["relevance"] = "done"

                            retrying = (
                                decision is False
                                and state.get("attempt", 0) < 3
                                and bool(
                                    state.get(
                                        "refined_query",
                                        ""
                                    ).strip()
                                )
                            )

                            if retrying:

                                statuses["search"] = "retry"

                                progress_area.warning(
                                    "🔄 Gemma wants better evidence. "
                                    "LangGraph is returning to Tavily "
                                    "with an improved question."
                                )

                            else:

                                statuses["highlights"] = "active"
                                progress_slot.progress(40, text="Relevance check completed")

                                if decision:

                                    progress_area.success(
                                        "✅ Gemma found relevant evidence. "
                                        "Moving to report writing."
                                    )

                                else:

                                    progress_area.warning(
                                        "⚠️ Moving to report writing "
                                        "with the available evidence. "
                                        "The report should disclose "
                                        "any information gaps."
                                    )

                        elif node_name == "generate_highlights":

                            statuses["highlights"] = "done"
                            statuses["synthesis"] = "active"

                            progress_slot.progress(
                                65,
                                text="Five research highlights generated"
                            )

                            progress_area.info(
                                "Research highlights are ready. "
                                "Gemma is now preparing your detailed report."
                            )

                        elif node_name == "synthesize_report":

                            statuses["synthesis"] = "done"
                            statuses["response"] = "active"
                            progress_slot.progress(85, text="Writing detailed report")

                            progress_area.success(
                                "✍️ Gemma has completed the report!"
                            )

                        render_workflow(
                            workflow_placeholder,
                            statuses,
                            state,
                            decision,
                            reason
                        )

            statuses["response"] = "done"
            progress_slot.progress(100, text="Research completed")

            render_workflow(
                workflow_placeholder,
                statuses,
                state,
                decision,
                reason
            )

            st.session_state["research_query"] = query.strip()

            st.session_state["research_report"] = state.get(
                "report",
                ""
            )

            st.session_state["research_sources"] = state.get(
                "sources",
                []
            )

            st.session_state["research_domains"] = state.get(
                "domains",
                []
            )

            progress_area.success(
                "🏆 Research mission completed successfully!"
            )

        except requests.exceptions.ConnectionError:

            st.error(
                "Cannot connect to Ollama. "
                "Make sure Ollama is running at localhost:11434."
            )

        except requests.exceptions.Timeout:

            st.error(
                "Ollama request timed out. Please try again."
            )

        except requests.exceptions.HTTPError as error:

            st.error(f"API request failed: {error}")

        except KeyError:

            st.error(
                "TAVILY_API_KEY is missing from "
                ".streamlit/secrets.toml."
            )

        except Exception as error:

            st.error(
                f"Research workflow failed: {error}"
            )


# --------------------------------------------------
# FINAL REPORT
# --------------------------------------------------

if st.session_state.get("research_report"):

    st.divider()

    st.subheader("📄 Your Research Report")

    st.caption(
        "Research topic: "
        + st.session_state["research_query"]
    )

    report = st.session_state["research_report"]

    st.markdown(report)

    st.download_button(
        "⬇️ Download Research Report",
        data=report,
        file_name="web_research_report.md",
        mime="text/markdown"
    )

    st.divider()

    st.subheader("🌐 Retrieved Sources")

    sources = st.session_state.get(
        "research_sources",
        []
    )

    for index, source in enumerate(sources, 1):

        with st.container(border=True):

            st.markdown(
                f"**[{index}] "
                f"{source.get('title', 'Untitled')}**"
            )

            if source.get("url"):

                st.markdown(
                    f"[Open source]({source['url']})"
                )

