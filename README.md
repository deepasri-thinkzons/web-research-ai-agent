# Web Research AI Agent

<p align="center">
  <strong>AI-powered web research, analysis, and report generation.</strong>
</p>

<p align="center">
  <a href="https://web-research-ai-agent.streamlit.app/">
    <strong>Launch Live Application</strong>
  </a>
</p>

---

## About the Project

Web Research AI Agent is an AI-powered application that searches the web, evaluates relevant information, and generates structured research reports.

It combines **Tavily, LangGraph, Google Gemini, Flutter, FastAPI, and Supabase** to automate the research process.

### Key Features

- Web search using Tavily.
- Multi-step research workflow using LangGraph.
- AI-powered analysis using Google Gemini.
- Research reports in different styles.
- Research highlights and source collection.
- Supabase database for saving research history.
- Responsive Flutter web interface with interactive navigation and cursor effects.
- Paginated research history with five records per page.
- Structured Markdown reports with definitions, findings tables, bullet points, workflow diagrams, and conclusions.
- FastAPI backend for Flutter research and history requests.
- Interactive Streamlit interface.
- Cloud deployment through Streamlit Community Cloud.

---

## System Architecture

```mermaid
flowchart TD
    A["User"] --> B["Streamlit Interface"]
    B --> C["FastAPI or Streamlit Interface"]
    C --> D["LangGraph Research Agent"]
    D --> E["Tavily Web Search"]
    E --> F["Relevant Information"]
    F --> G["Google Gemini Analysis"]
    G --> H["Structured Research Report"]
    H --> I["Flutter or Streamlit Results"]
    H --> J["Supabase Database"]
    J --> K["Paginated Research History"]
```

---

## AI Agent Workflow

The research process is organized into five main stages.

```mermaid
flowchart TD
    A["1. User Research Query"] --> B["2. Web Search"]
    B --> C["3. Relevance Evaluation"]
    C --> D{"Relevant Results?"}
    D -->|Yes| E["4. AI Analysis and Synthesis"]
    D -->|No| B
    E --> F["5. Report Generation"]
    F --> G["Display Report and Highlights"]
    G --> H["Save Research History"]
```

### Workflow Explanation

| Stage | Process | Description |
|---|---|---|
| 1 | User Query | User enters a research topic. |
| 2 | Web Search | Tavily searches the web for information. |
| 3 | Relevance Evaluation | LangGraph workflow evaluates the retrieved information. |
| 4 | AI Analysis | Gemini analyzes and combines relevant information. |
| 5 | Report Generation | The application displays the final report and research highlights. |

### Flutter Branch Features

The `feature/flutter-research-ui` branch adds a complete Flutter web experience:

- Bright, responsive landing page with a bold two-column hero.
- Cursor-following glow and interactive visual elements.
- Scroll-driven “How it works” workflow.
- Role-based cards and hover-driven use-case descriptions.
- Short topic labels with full questions applied to the research input.
- Five-item history pagination with Previous and Next controls.
- Functional footer navigation.
- Structured reports containing:
  - Executive answer
  - Key definitions
  - Findings table
  - Bulleted findings and limitations
  - Analysis
  - Mermaid workflow
  - Conclusion
- Bold important phrases and highlighted section headings.

---

## Database Workflow

Supabase stores previous research queries and their generated results.

```mermaid
flowchart TD
    A["Research Completed"] --> B["Prepare Research Record"]
    B --> C["Supabase Client"]
    C --> D["Supabase PostgreSQL"]
    D --> E["research_history Table"]
    E --> F["Retrieve Recent Records"]
    F --> G["Display Research History"]
```

### Database Table

**Table:** `research_history`

| Column | Data Type | Purpose |
|---|---|---|
| id | UUID | Unique record identifier |
| query | TEXT | User research query |
| report | TEXT | Generated research report |
| highlights | JSONB | Research highlights |
| sources | JSONB | Collected research sources |
| created_at | TIMESTAMPTZ | Record creation time |

### SQL Table Setup

Run this SQL in your Supabase SQL Editor:

```sql
CREATE TABLE IF NOT EXISTS public.research_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    query TEXT NOT NULL,
    report TEXT NOT NULL,
    highlights JSONB DEFAULT '[]'::jsonb,
    sources JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

Configure the required Row Level Security policies in Supabase according to your application's access model. Do not expose a service-role key in the frontend or public repository.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Main programming language |
| Flutter | Responsive web interface |
| FastAPI | Flutter backend API |
| Streamlit | User interface |
| LangGraph | AI agent workflow orchestration |
| Tavily | Web search |
| Google Gemini | AI analysis and report generation |
| Supabase | Research history database |
| Git and GitHub | Version control |
| Streamlit Community Cloud | Application deployment |

---

## API Configuration

The application uses separate services for web search, AI analysis, and database storage.

```mermaid
flowchart TD
    A["Application Configuration"] --> B["Tavily API Key"]
    A --> C["Google Gemini API Key"]
    A --> D["Supabase URL"]
    A --> E["Supabase Publishable Key"]
    B --> F["Web Search"]
    C --> G["AI Analysis"]
    D --> H["Database Connection"]
    E --> H
```

### Local Secrets Configuration

Create the file:

`.streamlit/secrets.toml`

Add your own credentials:

```toml
TAVILY_API_KEY = "your_tavily_api_key"
GOOGLE_API_KEY = "your_google_api_key"

SUPABASE_URL = "your_supabase_project_url"
SUPABASE_PUBLISHABLE_KEY = "your_supabase_publishable_key"
```

Never upload `secrets.toml` or private API keys to GitHub.

---

## Project Structure

```text
web-research-ai-agent/
│
├── agents/
│   └── research_agent.py
│
├── api/
│   ├── main.py
│   ├── routes/
│   └── schemas/
│
├── database/
│   └── supabase_client.py
│
├── frontend/
│   └── flutter_app/
│       ├── lib/
│       ├── test/
│       └── pubspec.yaml
│
├── utils/
│   └── config.py
│
├── .streamlit/
│   └── secrets.toml.example
│
├── research_app.py
├── app.py
├── requirements.txt
├── README.md
└── .gitignore
```

### Main File Responsibilities

| File | Responsibility |
|---|---|
| `research_app.py` | Streamlit interface and research execution |
| `app.py` | Application entry point, if used |
| `api/main.py` | FastAPI application for Flutter requests |
| `agents/research_agent.py` | LangGraph research workflow and Gemini integration |
| `frontend/flutter_app/lib/main.dart` | Flutter landing page, history, and report interface |
| `database/supabase_client.py` | Save and retrieve research history |
| `utils/config.py` | Application configuration |
| `requirements.txt` | Python dependencies |
| `.streamlit/secrets.toml` | Local API credentials |

---

## Installation and Local Setup

### 1. Clone the Repository

```powershell
git clone https://github.com/deepasri-thinkzons/web-research-ai-agent.git

cd web-research-ai-agent
```

### 2. Create Virtual Environment

```powershell
python -m venv .venv

.\.venv\Scripts\Activate.ps1
```

### 3. Install Dependencies

```powershell
python -m pip install --upgrade pip

pip install -r requirements.txt
```

### 4. Configure API Credentials

Create `.streamlit/secrets.toml` and add the required credentials.

### 5. Run the Application

```powershell
streamlit run research_app.py
```

Open the local URL displayed in the terminal.

### Run the Flutter Interface

```powershell
cd frontend/flutter_app

flutter pub get

flutter run -d chrome
```

Run the FastAPI backend separately:

```powershell
uvicorn api.main:app --reload
```

---

## Deployment Workflow

The application is deployed using GitHub and Streamlit Community Cloud.

```mermaid
flowchart TD
    A["Local Development"] --> B["Git Commit"]
    B --> C["Push to GitHub"]
    C --> D["Streamlit Community Cloud"]
    D --> E["Install Requirements"]
    E --> F["Load Cloud Secrets"]
    F --> G["Deploy Application"]
    G --> H["Live Web Application"]
```

### Live Application

[https://web-research-ai-agent.streamlit.app/](https://web-research-ai-agent.streamlit.app/)

For deployment, configure the repository, deployment branch, main file path (`research_app.py`), and application secrets in Streamlit Community Cloud.

---

## Development Workflow

```powershell
git status

git add README.md agents/research_agent.py frontend/flutter_app/lib/main.dart frontend/flutter_app/pubspec.yaml frontend/flutter_app/pubspec.lock frontend/flutter_app/test/widget_test.dart api/routes/history.py

git commit -m "Add responsive Flutter research experience"

git push origin feature/flutter-research-ui
```

Use the appropriate feature or deployment branch for your changes.

---

## Future Improvements

- Advanced research quality evaluation.
- Export reports to PDF and DOCX.
- Improved source verification.
- Research report sharing.
- More report customization options.
- Enhanced research history management.

---

## Project Summary

**Tavily searches. LangGraph coordinates. Gemini analyzes. Supabase remembers. Streamlit presents.**

The goal is to make web research easier through an organized, multi-step AI agent workflow.

---

<p align="center">
  <strong>Web Research AI Agent</strong><br>
  Built with Python, LangGraph, Gemini, Tavily, Streamlit, and Supabase.
</p>
