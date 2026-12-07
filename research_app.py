import streamlit as st

from agents.research_agent import (
    DEFAULT_GEMINI_MODEL,
    GeminiServiceError,
    build_research_graph,
)
from database.supabase_client import save_research_record, get_research_history
from utils.config import MissingSecretError, get_missing_secrets, get_secret

report_style = "Combined"  # Default reporting style


# --------------------------------------------------
# PAGE CONFIGURATION
# --------------------------------------------------

st.set_page_config(
    page_title="Web Research AI Agent",
    layout="wide"
)




# KID_FRIENDLY_SPACING
st.markdown("""
<style>
/* Spacious page layout */
.block-container {
    padding: 2.5rem 4rem 3.5rem 4rem;
    max-width: 1500px;
}

h1 {
    padding: 0.8rem 0 1rem 0;
    font-weight: 750;
}

h2 {
    padding: 1.2rem 0 0.8rem 0;
}

h3 {
    padding: 0.9rem 0 0.7rem 0;
}

div[data-testid="stVerticalBlockBorderWrapper"] {
    padding: 2rem !important;
    border-radius: 18px;
}

textarea, input {
    padding: 16px !important;
    border-radius: 12px !important;
}

.stButton > button,
.stFormSubmitButton > button {
    padding: 0.85rem 1.5rem;
    min-height: 3.2rem;
    border-radius: 12px;
    font-weight: 650;
}

div[data-baseweb="select"] > div {
    min-height: 3.1rem;
    border-radius: 12px;
}

div[data-testid="stExpander"] {
    border-radius: 14px;
    margin: 0.8rem 0 1rem 0;
}

div[data-testid="stVerticalBlock"] {
    gap: 1.2rem;
}

[data-testid="stForm"] {
    padding: 1.5rem;
    border-radius: 16px;
}

/* ChatGPT-style report typography */
[data-testid="stMarkdownContainer"] {
    line-height: 1.75;
}

[data-testid="stMarkdownContainer"] p {
    margin-bottom: 1.1rem;
    line-height: 1.75;
}

[data-testid="stMarkdownContainer"] h1,
[data-testid="stMarkdownContainer"] h2,
[data-testid="stMarkdownContainer"] h3 {
    margin-top: 1.5rem;
    margin-bottom: 0.8rem;
    line-height: 1.35;
}

[data-testid="stMarkdownContainer"] ul,
[data-testid="stMarkdownContainer"] ol {
    padding-left: 1.6rem;
    margin: 0.5rem 0 1.2rem 0;
}

[data-testid="stMarkdownContainer"] li {
    margin-bottom: 0.45rem;
    line-height: 1.7;
}

@media (max-width: 768px) {
    .block-container {
        padding: 1.5rem 1rem 2.5rem 1rem;
    }

    div[data-testid="stVerticalBlockBorderWrapper"] {
        padding: 1.25rem !important;
    }

    [data-testid="stForm"] {
        padding: 1rem;
    }
}

</style>
""", unsafe_allow_html=True)
# --------------------------------------------------
# KID-FRIENDLY WORKFLOW DESIGN
# --------------------------------------------------







def render_workflow(placeholder, statuses, state=None, decision=None, reason=""):
    """Display five real research findings after Gemini generates them."""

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

st.title("Web Research AI Agent")

st.caption(
    "Your AI research assistant uses Tavily, LangGraph, "
    "and Google Gemini to explore a topic and create a report."
)

st.markdown(
    "### Let's start a research adventure!"
)


# --------------------------------------------------
# RESEARCH QUESTION FORM
# --------------------------------------------------

with st.container(border=True):

    st.subheader("What would you like to discover?")

    with st.form("research_form"):

        query = st.text_area(
            "Enter your research question",
            placeholder=(
                "Example: How does artificial intelligence "
                "help robots understand the world?"
            ),
            height=100
        )

        report_style = st.selectbox(
            "Choose your reporting style",
            options=[
                "Detailed",
                "Conclusive",
                "Analytical",
                "Combined"
            ],
            index=3,
            help=(
                "Detailed: In-depth explanation and examples. "
                "Conclusive: Short answer and final takeaway. "
                "Analytical: Critical examination and comparisons. "
                "Combined: Detailed explanation, analysis and conclusion."
            )
        )

        style_descriptions = {
            "Detailed": "In-depth explanation, findings and examples",
            "Conclusive": "Short, direct answer and final takeaway",
            "Analytical": "Critical analysis, comparisons and evidence",
            "Combined": "Detailed explanation + analysis + conclusion"
        }

        st.caption(style_descriptions[report_style])

        button_col, progress_col = st.columns([1, 2])

        with button_col:
            submitted = st.form_submit_button(
                "Start AI Research",
                type="primary",
                width="stretch"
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
            missing_keys = get_missing_secrets(("TAVILY_API_KEY", "GOOGLE_API_KEY"))
            if missing_keys:
                raise MissingSecretError(
                    "Missing required API key(s): "
                    + ", ".join(missing_keys)
                    + ". Add them to .streamlit/secrets.toml (or Streamlit Community Cloud Secrets)."
                )

            tavily_key = get_secret("TAVILY_API_KEY")
            google_key = get_secret("GOOGLE_API_KEY")

            model = DEFAULT_GEMINI_MODEL

            graph = build_research_graph(
                tavily_api_key=tavily_key,
                google_api_key=google_key,
                model_name=model,
                report_style=report_style
            )

            state = {
                "query": query.strip(),
                "search_query": query.strip(),
                "attempt": 0,
                "report_style": report_style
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
                "Your AI research adventure has started!"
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
                                "Tavily found web information. "
                                "Gemini is checking the results now."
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
                                    "Gemini wants better evidence. "
                                    "LangGraph is returning to Tavily "
                                    "with an improved question."
                                )

                            else:

                                statuses["highlights"] = "active"
                                progress_slot.progress(40, text="Relevance check completed")

                                if decision:

                                    progress_area.success(
                                        "Gemini found relevant evidence. "
                                        "Moving to report writing."
                                    )

                                else:

                                    progress_area.warning(
                                        "Moving to report writing "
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
                                "Gemini is preparing your selected report style."
                            )

                        elif node_name == "synthesize_report":

                            statuses["synthesis"] = "done"
                            statuses["response"] = "active"
                            progress_slot.progress(85, text=f"Writing {report_style} report")

                            progress_area.success(
                                "Gemini has completed the report!"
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
            st.session_state["research_report_style"] = report_style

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

            # SAVE COMPLETED RESEARCH TO SUPABASE
            try:
                save_research_record(
                    query=query.strip(),
                    report=state.get("report", ""),
                    highlights=state.get("research_highlights", []),
                    sources=state.get("sources", [])
                )

                st.success("Research saved to Supabase history.")

            except Exception as database_error:
                st.warning(
                    "Research completed, but Supabase could not save "
                    "the record: " + str(database_error)
                )

            progress_area.success(
                "Research mission completed successfully!"
            )

        except MissingSecretError as config_error:

            st.error(str(config_error))

        except GeminiServiceError as gemini_error:

            st.error(str(gemini_error))

        except Exception as error:

            st.error(
                f"Research workflow failed: {error}"
            )




# --------------------------------------------------
# RESEARCH HISTORY - SUPABASE
# --------------------------------------------------

st.divider()
st.subheader("Research History")
st.caption("Previously completed research queries and reports.")

try:
    history_records = get_research_history(limit=30)

    if not history_records:
        st.info("No previous research records found.")

    else:
        st.caption(
            "Showing the latest "
            + str(len(history_records))
            + " research records."
        )

        for record in history_records:

            history_query = record.get("query", "Untitled research")
            history_date = record.get("created_at", "")
            record_id = record.get("id", history_query)

            with st.expander(
                str(history_query) + " | " + str(history_date)
            ):

                st.markdown("**Research Question**")
                st.write(history_query)

                highlights = record.get("highlights") or []

                if isinstance(highlights, list) and highlights:
                    st.markdown("**Research Highlights**")

                    for index, highlight in enumerate(highlights, 1):
                        st.markdown(
                            f"**{index}.** {highlight}"
                        )

                history_report = record.get("report", "")

                if history_report:
                    st.markdown("**Research Report**")
                    st.markdown(history_report)

                    st.download_button(
                        "Download Previous Report",
                        data=history_report,
                        file_name="research_history_report.md",
                        mime="text/markdown",
                        key="history_download_" + str(record_id)
                    )

                history_sources = record.get("sources") or []

                if history_sources:
                    st.markdown("**Retrieved Sources**")

                    for index, source in enumerate(history_sources, 1):
                        title = source.get("title", "Untitled")
                        url = source.get("url", "")

                        if url:
                            st.markdown(
                                f"{index}. [{title}]({url})"
                            )

except Exception as history_error:
    st.warning(
        "Unable to load Supabase research history: "
        + str(history_error)
    )


# --------------------------------------------------
# FINAL REPORT
# --------------------------------------------------

if st.session_state.get("research_report"):

    st.divider()

    st.subheader("Your Research Report")

    st.caption(
        "Research topic: "
        + st.session_state["research_query"]
    )

    st.caption(
        "Reporting style: "
        + st.session_state.get("research_report_style", "Combined")
    )

    report = st.session_state["research_report"]

    st.markdown(report)

    st.download_button(
        "Download Research Report",
        data=report,
        file_name="web_research_report.md",
        mime="text/markdown"
    )
