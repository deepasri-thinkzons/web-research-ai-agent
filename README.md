# Web Research AI Agent

An AI-powered web research application that searches the internet, analyzes retrieved information, extracts key highlights, and generates structured research reports using LangGraph and Google Gemini.

The application combines **Tavily Search, LangGraph, Google Gemini (`gemini-2.5-flash`), Streamlit, and Supabase** to automate the research process from query submission to report generation and history storage.

---

## 1. Project Overview

The Web Research AI Agent helps users research topics without manually visiting multiple websites and organizing information.

Users enter a research query, select a reporting style, and start the research process. The agent searches the web via Tavily, evaluates result relevance (refining the query up to 3 attempts if needed), extracts five concise research highlights, and generates a structured report using Google Gemini (`gemini-2.5-flash`).

Completed research records are stored in Supabase so users can revisit previous queries, highlights, reports, and sources.

### Key Features

- Automated web research using the Tavily API.
- Multi-step agent workflow using LangGraph (`web_search` → `relevance_check` → `generate_highlights` → `synthesize_report`).
- AI relevance checking, highlight extraction, and report generation using Google Gemini (`gemini-2.5-flash`) via `langchain-google-genai`.
- Four reporting styles: **Detailed**, **Conclusive**, **Analytical**, and **Combined**.
- Workflow progress updates displayed in Streamlit.
- Automatic extraction of five question-specific research highlights.
- Supabase PostgreSQL integration for saving and browsing the latest 30 research records.
- Ready for public deployment on **Streamlit Community Cloud** (no local Ollama runtime or OpenAI API required).

---

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Main programming language |
| Streamlit | Web application interface |
| LangGraph | Research workflow orchestration |
| LangChain Core & Google GenAI | `ChatGoogleGenerativeAI` integration |
| Google Gemini (`gemini-2.5-flash`) | Relevance evaluation, highlight extraction, and report generation |
| Tavily API | Internet search and content retrieval |
| Supabase | Cloud PostgreSQL database and research history |

---

## 3. System Architecture

```mermaid
flowchart TD
    A[User] --> B[Streamlit Interface]
    B --> C[Research Query & Reporting Style]
    C --> D[LangGraph Workflow]

    D --> E[Tavily Web Search]
    E --> F[Retrieve Web Content]
    F --> G[Gemini Relevance Check]
    G -->|Refine query up to 3 attempts| E
    G -->|Proceed| H[Gemini Extract 5 Highlights]

    H --> I[Gemini Synthesize Report]
    I --> J[Display Report & Highlights]
    J --> K[Save Research Record]
    K --> L[Supabase Database]

    L --> M[Latest 30 Research History]
    M --> B
```

### Architecture Explanation

1. **User Interface – Streamlit ([research_app.py](research_app.py))**
   - Accepts the research query and reporting style.
   - Displays workflow progress, five research highlights, and the generated Markdown report with download support.
   - Displays the latest 30 research records from Supabase.
2. **Workflow Orchestration – LangGraph ([agents/research_agent.py](agents/research_agent.py))**
   - Coordinates web search, relevance evaluation (with automatic query refinement), highlight extraction, and report synthesis.
3. **Web Search – Tavily ([tools/web_search.py](tools/web_search.py))**
   - Searches the web and returns normalized titles, URLs, snippets, and relevance scores.
4. **AI Processing – Google Gemini (`gemini-2.5-flash`)**
   - Uses `ChatGoogleGenerativeAI` with `GOOGLE_API_KEY` to evaluate evidence, extract five highlights in JSON mode, and write the final report.
5. **Database – Supabase ([database/supabase_client.py](database/supabase_client.py))**
   - Persists completed research queries, reports, highlights, and sources in `public.research_history`.

---

## 4. Reporting Styles

| Reporting Style | Description |
|---|---|
| **Detailed** | Comprehensive explanation covering background, concepts, findings, applications, and limitations |
| **Conclusive** | Concise, direct answer focusing on key findings, final conclusion, and recommendations |
| **Analytical** | Critical examination comparing viewpoints, patterns, strengths, weaknesses, and information gaps |
| **Combined** | Combines detailed explanation with critical analysis and a clear conclusion |

---

## 5. Project Structure

```text
web-research-ai-agent/
│
├── agents/
│   └── research_agent.py        # LangGraph workflow and Gemini API integration
│
├── database/
│   ├── __init__.py
│   └── supabase_client.py       # Supabase persistence and history retrieval
│
├── tools/
│   └── web_search.py            # Tavily search client wrapper
│
├── utils/
│   ├── __init__.py
│   └── config.py                # Secrets and environment-variable configuration helpers
│
├── .streamlit/
│   └── secrets.toml.example     # Example secrets template
│
├── research_app.py              # Main Streamlit application entry point
├── requirements.txt             # Python package dependencies
├── .gitignore
└── README.md
```

---

## 6. Local Setup and Running

### Prerequisites

- Python 3.10 or later
- Git
- A **Tavily API key** ([https://tavily.com/](https://tavily.com/))
- A **Google AI Studio API key** ([https://aistudio.google.com/](https://aistudio.google.com/))
- A **Supabase project** ([https://supabase.com/](https://supabase.com/))

### Step 1: Clone the Repository

```powershell
git clone -b deploy/gemini-streamlit-cloud https://github.com/deepasri-thinkzons/web-research-ai-agent.git
cd web-research-ai-agent
```

### Step 2: Create and Activate a Virtual Environment

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
```

### Step 3: Install Dependencies

```powershell
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### Step 4: Configure Secrets

Copy `.streamlit/secrets.toml.example` to `.streamlit/secrets.toml` and fill in your credentials:

```toml
TAVILY_API_KEY = "YOUR_TAVILY_API_KEY"
GOOGLE_API_KEY = "YOUR_GOOGLE_API_KEY"
SUPABASE_URL = "YOUR_SUPABASE_PROJECT_URL"
SUPABASE_PUBLISHABLE_KEY = "YOUR_SUPABASE_PUBLISHABLE_KEY"
```

Alternatively, export these same four keys as environment variables (`TAVILY_API_KEY`, `GOOGLE_API_KEY`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`).

**Important:** Never commit `.streamlit/secrets.toml` or expose a Supabase `service_role` key.

### Step 5: Supabase Table Setup

If your Supabase project does not already have `public.research_history`, run the following SQL in the Supabase SQL Editor:

```sql
CREATE TABLE IF NOT EXISTS public.research_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    query TEXT NOT NULL,
    report TEXT NOT NULL,
    highlights JSONB DEFAULT '[]'::jsonb,
    sources JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.research_history ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT ON public.research_history TO anon;

DROP POLICY IF EXISTS "Allow public research history insert"
ON public.research_history;

CREATE POLICY "Allow public research history insert"
ON public.research_history
FOR INSERT
TO anon
WITH CHECK (true);

DROP POLICY IF EXISTS "Allow public research history read"
ON public.research_history;

CREATE POLICY "Allow public research history read"
ON public.research_history
FOR SELECT
TO anon
USING (true);
```

**Security note:** These policies allow anonymous users to read and insert shared research records. Do not store confidential or sensitive queries without adding authentication and row-level ownership policies.

### Step 6: Run Locally

```powershell
python -m streamlit run research_app.py
```

Open `http://localhost:8501` in your browser.

---

## 7. Streamlit Community Cloud Deployment

### Deployment Settings

1. Push the `deploy/gemini-streamlit-cloud` branch to GitHub (`deepasri-thinkzons/web-research-ai-agent`).
2. Sign in to [Streamlit Community Cloud](https://share.streamlit.io/) and click **Create app** (or **Deploy an app**).
3. Configure the deployment fields:
   - **Repository:** `deepasri-thinkzons/web-research-ai-agent`
   - **Branch:** `deploy/gemini-streamlit-cloud`
   - **Main file path:** `research_app.py`
4. Open **Advanced settings** → **Secrets** and paste:

```toml
TAVILY_API_KEY = "YOUR_TAVILY_API_KEY"
GOOGLE_API_KEY = "YOUR_GOOGLE_API_KEY"
SUPABASE_URL = "YOUR_SUPABASE_PROJECT_URL"
SUPABASE_PUBLISHABLE_KEY = "YOUR_SUPABASE_PUBLISHABLE_KEY"
```

5. Click **Deploy** and wait for `requirements.txt` installation to complete.

### Post-Deployment Verification Checklist

- Confirm the app loads without missing-secret warnings.
- Run a sample query and verify Tavily search results, five highlights, and a `gemini-2.5-flash` report appear.
- Confirm the completed record appears under **Research History** (persisted in Supabase).

---

## 8. Error Handling and Troubleshooting

| Issue | Possible Solution |
|---|---|
| Missing API key / secret error | Verify `TAVILY_API_KEY`, `GOOGLE_API_KEY`, `SUPABASE_URL`, and `SUPABASE_PUBLISHABLE_KEY` are set in `.streamlit/secrets.toml` (local) or Streamlit Cloud Secrets |
| Gemini authentication error | Verify `GOOGLE_API_KEY` from Google AI Studio is active and has no typos |
| Gemini quota / rate limit error | Wait briefly and retry, or check your Google AI Studio quota limits |
| Tavily search error | Check `TAVILY_API_KEY` and available search credits |
| Supabase connection or table error | Verify `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and that `public.research_history` exists with RLS policies |
| Dependency import error | Activate `.venv` and run `pip install -r requirements.txt` |

---

## 9. Security Considerations

- Store credentials in `.streamlit/secrets.toml` locally or Streamlit Cloud Secrets in production.
- Keep `.streamlit/secrets.toml` and `.env` excluded in `.gitignore`.
- Never expose Supabase `service_role` keys in client code or secrets templates.
- Treat Supabase research history as shared public data while using anonymous RLS policies.
