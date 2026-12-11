# Web Research AI Agent – Flutter UI

An AI-powered web research application with a modern Flutter interface and an intelligent Python-based research backend.

The application allows users to submit research questions, monitor the AI research workflow, explore generated insights, view research reports, and access previous research sessions.

## Project Overview

This branch introduces a dedicated Flutter frontend while preserving the existing Python research agent and its backend architecture.

**Branch:** `feature/flutter-research-ui`

**Frontend location:** `frontend/flutter_app/`

### Key Features

- Modern, responsive Flutter Web interface.
- AI-powered web research.
- Research Studio for submitting research queries.
- Live research workflow and progress visualization.
- AI-generated research highlights.
- Structured research reports.
- Multiple report styles:
  - Detailed
  - Conclusive
  - Analytical
  - Combined
- Research history with pagination (10 records per page).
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
| AI Model | Existing backend LLM configuration |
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
├── frontend/
│   └── flutter_app/
│       ├── lib/
│       │   ├── core/
│       │   ├── models/
│       │   ├── services/
│       │   ├── widgets/
│       │   ├── pages/
│       │   └── main.dart
│       │
│       ├── assets/
│       ├── test/
│       ├── web/
│       ├── pubspec.yaml
│       └── README.md
│
├── agents/
│   └── research_agent.py
│
├── authentication/
│
├── tools/
│   └── web_search.py
│
├── utils/
│   └── config.py
│
├── .streamlit/
│
├── research_app.py
├── app.py
├── requirements.txt
├── .gitignore
└── README.md
```

*The Flutter directory structure represents the planned frontend organization; individual files may evolve during implementation.*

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

## Backend Integration

The Flutter frontend is designed to communicate with the existing Python research backend.

The backend remains responsible for:

- Research workflow execution.
- LangGraph orchestration.
- Tavily search integration.
- AI relevance evaluation.
- Research highlights generation.
- Report generation.
- Supabase research history operations.

The Flutter frontend handles presentation, navigation, user interactions, and displaying backend results.

**Important:** The API endpoints and request/response models must match the actual Python API implementation before connecting the frontend.

## Supabase Integration

Supabase is used for research history and query persistence.

Planned functionality:

- Store research queries.
- Store generated research results.
- Retrieve previous research sessions.
- Display history with 10 records per page.
- Generate short titles for saved sessions.
- Open previous research results.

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

**Branch:** `feature/flutter-research-ui`

**Frontend:** Flutter and Dart

**Backend:** Python, LangGraph and Tavily

**Database:** Supabase

---

*Smarter Research. Better Insights. Powered by AI.*