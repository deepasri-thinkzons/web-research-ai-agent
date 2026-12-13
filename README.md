# Web Research AI Agent

An AI-powered research app with a Flutter web frontend, a Python/FastAPI backend, and a LangGraph research workflow.

**Live app:** [GitHub Pages](https://deepasri-thinkzons.github.io/web-research-ai-agent/)

**Backend API:** [Render](https://web-research-ai-agent-api.onrender.com) · [API docs](https://web-research-ai-agent-api.onrender.com/docs) · [Health check](https://web-research-ai-agent-api.onrender.com/health)

## Project Overview

This branch deploys the Flutter frontend to GitHub Pages and connects it to the Python API hosted on Render.

**Branch:** `feature/flutter-research-ui`

**Frontend location:** `frontend/flutter_app/`

### Key Features

- Modern, responsive Flutter Web interface.
- AI-powered web research.
- Research Studio for submitting research queries.
- Live research workflow and progress visualization.
- AI-generated research highlights.
- Structured research reports.
- Report styles: Detailed, Conclusive, Analytical, Combined, Comparative, and Executive Brief.
- Paginated research history.
- Generated short titles for saved research sessions.
- Supabase-based research history storage.
- Results and source information display.
- Application settings.

## Application Pages

| Page | Description |
|---|---|
| Dashboard | Research overview and quick access |
| Research Studio | Enter research questions and start research |
| Results | View generated highlights and research reports |
| History | Browse previous research sessions |
| Settings | Manage application preferences |

## Technology Stack

| Component | Technology |
|---|---|
| Frontend | Flutter |
| Programming Language | Dart |
| Backend | Python |
| AI Workflow | LangGraph |
| Web Search | Tavily API |
| AI Model | Google Gemini |
| Database | Supabase |
| Version Control | Git and GitHub |

## System Architecture

The Flutter frontend communicates with the existing Python backend through an API layer.

```text
          USER
           |
           v
    FLUTTER WEB UI
           |
           v
      PYTHON API
           |
           v
    LANGGRAPH AGENT
           |
           v
      TAVILY SEARCH
           |
           v
   RETRIEVE WEB CONTENT
           |
           v
   RELEVANCE EVALUATION
           |
           v
      AI ANALYSIS
           |
           v
    RESEARCH HIGHLIGHTS
           |
           v
    REPORT GENERATION
           |
           v
     FLUTTER RESULTS
           |
           v
    SUPABASE HISTORY
```

## Research Workflow

1. **Submit Query:** The user enters a research question through Research Studio.
2. **Web Search:** The Python research agent retrieves relevant information using Tavily.
3. **Relevance Evaluation:** LangGraph coordinates the research and relevance-checking workflow.
4. **AI Analysis:** The configured language model analyzes retrieved information.
5. **Research Highlights:** Five research-question-specific highlights are generated.
6. **Report Generation:** The system generates a structured report using the selected report style.
7. **Results Display:** Flutter displays the generated report and research information.
8. **History Storage:** Research queries and results are stored in Supabase for future access.

## Project Structure

```text
web-research-ai-agent/
│
├── api/                  # FastAPI application, routes, and schemas
├── frontend/flutter_app/ # Flutter web and Android client
├── agents/
├── tools/
├── utils/
├── requirements.txt
└── README.md
```

## Deployment

The frontend is served from GitHub Pages and sends API requests to Render:

```text
Browser → GitHub Pages (Flutter Web)
       → Render FastAPI (/research/ and /history/)
       → LangGraph research agent → Tavily + Google Gemini
       → Supabase research_history table
```

The GitHub Actions workflow at `.github/workflows/deploy-flutter.yml` builds the Flutter app with the `/web-research-ai-agent/` base path and deploys it whenever `feature/flutter-research-ui` is updated. In GitHub repository **Settings → Pages**, set the deployment source to **GitHub Actions**. The public app is [deepasri-thinkzons.github.io/web-research-ai-agent](https://deepasri-thinkzons.github.io/web-research-ai-agent/).

The Flutter API client targets `https://web-research-ai-agent-api.onrender.com`. To deploy the backend, configure a Render Web Service for this repository:

| Setting | Value |
|---|---|
| Build command | `pip install -r requirements.txt` |
| Start command | `uvicorn api.main:app --host 0.0.0.0 --port $PORT` |

Add these environment variables in Render's service settings. Keep credentials out of the frontend and source control.

| Variable | Used for |
|---|---|
| `TAVILY_API_KEY` | Web search |
| `GOOGLE_API_KEY` | Gemini research and report generation |
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_PUBLISHABLE_KEY` | Supabase API access |

The Supabase project must have a `research_history` table with fields compatible with the API's writes (`query`, `report`, `highlights`, `sources`) and a `created_at` field for sorting history. Visit the Render API's [`/health`](https://web-research-ai-agent-api.onrender.com/health) endpoint to check service availability or [`/docs`](https://web-research-ai-agent-api.onrender.com/docs) for the interactive API schema.

## Prerequisites

Install the following:

- Flutter SDK
- Dart SDK (included with Flutter)
- Visual Studio Code
- Flutter and Dart VS Code extensions
- Git
- Python 3.10+
- Existing Python backend dependencies
- Tavily API configuration
- Supabase project configuration

## Installation and Setup

### 1. Clone the Repository

```powershell
git clone https://github.com/deepasri-thinkzons/web-research-ai-agent.git

cd web-research-ai-agent
```

### 2. Switch to the Flutter Branch

```powershell
git checkout feature/flutter-research-ui
```

### 3. Verify Flutter Installation

```powershell
flutter doctor
```

### 4. Navigate to the Flutter Application

```powershell
cd frontend/flutter_app
```

### 5. Install Flutter Dependencies

```powershell
flutter pub get
```

### 6. Run the Flutter Web Application

```powershell
flutter run -d chrome
```

### 7. Build for Web Deployment

```powershell
flutter build web --release
```

The generated web application will be available inside:

```text
build/web/
```

## API

- `POST /research/` accepts `query` (3–1000 characters) and an optional `report_style`. Supported styles: `Detailed`, `Conclusive`, `Analytical`, `Combined`, `Comparative`, and `Executive Brief`; the default is `Combined`.
- `GET /history/?limit=5&offset=0` returns a page of saved research records.
- `GET /health` reports API health.

The research response includes the report, highlights, sources, status, and a `history_saved` flag. If Supabase history saving fails, the research result is still returned and `history_saved` is `false`.

## Supabase Integration

Supabase persists completed research in the `research_history` table. The API retrieves records in descending `created_at` order, with pagination (`limit` 1–50 and non-negative `offset`).

## Local Development

Install backend dependencies from the repository root with `python -m pip install -r requirements.txt`. Set the four Render environment variables above in your local shell, then start the API:

```powershell
python -m uvicorn api.main:app --reload
```

The API will be available at `http://127.0.0.1:8000`. In another terminal, run the Flutter app:

```powershell
cd frontend/flutter_app
flutter pub get
flutter run -d chrome
```

The committed Flutter API client points to the Render service. For local API integration, temporarily change `ApiService.baseUrl` in `lib/services/api_service.dart` to `http://127.0.0.1:8000`; restore the Render URL before publishing.

## Development Guidelines

- Keep Flutter UI code inside `frontend/flutter_app/`.
- Preserve existing Python backend files.
- Do not modify the existing LangGraph research logic unnecessarily.
- Keep API communication inside dedicated service classes.
- Separate UI widgets, models, services, and pages.
- Never commit API keys or private credentials.
- Keep Git commits focused and descriptive.

## Git Branch Management

Current development branch:

```text
feature/flutter-research-ui
```

Check the current branch:

```powershell
git branch
```

Check working-tree changes:

```powershell
git status
```

Commit Flutter UI changes:

```powershell
git add frontend/flutter_app README.md

git commit -m "Add Flutter research UI"

git push origin feature/flutter-research-ui
```

## Project Goals

The objective of this branch is to introduce a modern Flutter-based research interface without disrupting the existing AI research engine.

Future development can focus on:

- Complete Flutter and Python API integration.
- Real-time research progress updates.
- Responsive web interface.
- Improved report visualization.
- Research history and retrieval.
- Production web deployment.

## Author

**Project:** Web Research AI Agent

**Repository:** https://github.com/deepasri-thinkzons/web-research-ai-agent

**Deployment branch:** `feature/flutter-research-ui`

**Frontend:** Flutter and Dart

**Backend:** Python, LangGraph and Tavily

**Database:** Supabase

---

*Smarter Research. Better Insights. Powered by AI.*