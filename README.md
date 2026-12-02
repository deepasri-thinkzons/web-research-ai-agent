# Web Research AI Agent

An AI-powered web research application that searches the internet, evaluates retrieved information, generates research highlights, and produces structured research reports.

**Technology Stack:** Python, Streamlit, LangGraph, Tavily API, Ollama, and Gemma 3:1B.

## 1. Project Overview

The Web Research AI Agent automates the research process.

The user enters a research question. The agent performs the following operations:

1. Understands the research query.
2. Searches the internet using the Tavily API.
3. Retrieves relevant information and source links.
4. Evaluates the relevance of retrieved information.
5. Refines the search query when necessary.
6. Generates five AI-powered research highlights.
7. Produces a structured research report.
8. Displays the report and sources through Streamlit.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Main programming language |
| Streamlit | Interactive web interface |
| LangGraph | AI agent workflow orchestration |
| Tavily API | Web search and information retrieval |
| Ollama | Local LLM execution |
| Gemma 3:1B | Research analysis and report generation |
| Git and GitHub | Version control and project hosting |

## 3. System Architecture

The following diagram explains the complete research workflow.

```mermaid
flowchart TD
    A["User Research Query"] --> B["Streamlit Interface"]
    B --> C["LangGraph Research Agent"]
    C --> D["Tavily Web Search"]
    D --> E["Retrieve Search Results"]
    E --> F["Relevance Evaluation using Gemma"]
    F --> G{"Relevant Information?"}
    G -- "No" --> H["Refine Search Query"]
    H --> D
    G -- "Yes" --> I["Generate Five Research Highlights"]
    I --> J["Generate Research Report using Gemma"]
    J --> K["Display Report in Streamlit"]
    K --> L["Display Sources and Download Report"]
```

## 4. AI Agent Workflow

### Step 1: User Query

The user enters a research topic through the Streamlit interface.

Example:

> How is artificial intelligence used in healthcare?

The research query becomes the initial input to the LangGraph workflow.

### Step 2: Web Search

The agent sends the research query to the Tavily Search API.

Tavily retrieves relevant web information, including:

- Website titles
- Page content and snippets
- Source URLs
- Search result information

The retrieved information becomes the evidence used in subsequent AI processing.

### Step 3: Relevance Evaluation

Gemma 3:1B evaluates the retrieved search results against the original research question.

It checks whether the retrieved information is sufficient and relevant.

If the results are insufficient:

1. The agent identifies the information gap.
2. Gemma suggests a refined search query.
3. Tavily searches again using the refined query.
4. The agent evaluates the new results.

The workflow supports a maximum of three search attempts.

### Step 4: AI Research Highlights

After the relevance check is completed, Gemma analyzes the retrieved evidence and generates five research highlights.

The highlights are:

- Specific to the user's research question.
- Based on retrieved web information.
- Short and easy to understand.
- Generated dynamically for each research topic.

These are actual AI-generated findings, not predefined descriptions.

### Step 5: Research Report Generation

Gemma uses the retrieved web evidence and generated research highlights to prepare a structured research report.

The report contains:

1. Executive Summary
2. Introduction
3. Main Findings
4. Practical Applications
5. Key Takeaways
6. Limitations
7. References

### Step 6: Results Display

The Streamlit application displays:

- Research workflow progress.
- AI-generated research highlights.
- Final research report.
- Retrieved source links.
- Report download option.

## 5. Project Directory Structure

```text
web-research-ai-agent/
│
├── agents/
│   └── research_agent.py
│
├── tools/
│   └── web_search.py
│
├── authentication/
│   └── auth.py
│
├── utils/
│   └── config.py
│
├── database/
│
├── pages/
│
├── .streamlit/
│   ├── secrets.toml
│   └── secrets.toml.example
│
├── research_app.py
├── app.py
├── requirements.txt
├── README.md
└── .gitignore
```

### Important Files

| File | Responsibility |
|---|---|
| `research_app.py` | Main standalone research interface |
| `agents/research_agent.py` | LangGraph workflow and AI processing |
| `tools/web_search.py` | Tavily web search integration |
| `utils/config.py` | Application configuration |
| `requirements.txt` | Python dependencies |
| `app.py` | Main application entry point |

## 6. Prerequisites

Install the following before running the project:

- Python 3.10 or later
- Git
- Visual Studio Code
- Ollama
- Tavily API key

## 7. Local Installation

### Step 1: Clone the Repository

```bash
git clone https://github.com/deepasri-thinkzons/web-research-ai-agent.git
```

Move into the project directory:

```bash
cd web-research-ai-agent
```

### Step 2: Create a Virtual Environment

```bash
python -m venv .venv
```

Activate it in Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

### Step 3: Install Dependencies

```bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### Step 4: Configure Tavily API Key

Create or update this file:

`.streamlit/secrets.toml`

Add your Tavily API key:

```toml
TAVILY_API_KEY = "YOUR_TAVILY_API_KEY"
```

Replace the placeholder with your actual API key.

**Important:** Never upload `secrets.toml` or private API keys to GitHub.

### Step 5: Install and Start Ollama

Download Ollama:

https://ollama.com/

Download the Gemma model:

```bash
ollama pull gemma3:1b
```

Start the Ollama service:

```bash
ollama serve
```

If Ollama is already running as a background service, you do not need to start it again.

## 8. Run the Application

Activate the virtual environment:

```powershell
.venv\Scripts\Activate.ps1
```

Start the standalone research application:

```bash
python -m streamlit run research_app.py
```

Open the local URL displayed in the terminal.

Normally:

http://localhost:8501

## 9. AI Model Configuration

| Configuration | Value |
|---|---|
| LLM Platform | Ollama |
| Model | Gemma 3:1B |
| Model API | Ollama Chat API |
| API Endpoint | `http://localhost:11434/api/chat` |
| Search Provider | Tavily |
| Agent Framework | LangGraph |
| Maximum Search Attempts | 3 |

The project uses a locally running Ollama model for AI analysis and report generation.

An OpenAI API key is not required.

## 10. Data Pipeline

The data moves through the following stages:

```text
User Research Query
        |
        v
Tavily Search API
        |
        v
Retrieve Search Results
        |
        v
Extract Sources and Domains
        |
        v
Gemma Relevance Evaluation
        |
        v
Refine Query if Required
        |
        v
Generate Five AI Highlights
        |
        v
Gemma Report Generation
        |
        v
Streamlit Report Display
        |
        v
Download Report and View Sources
```

## 11. Error Handling and Limitations

- Tavily search requires a valid API key.
- Ollama must be installed and running locally.
- The Gemma model must be downloaded before execution.
- Internet access is required for web search.
- AI-generated content may contain inaccuracies and should be checked against original sources.
- Search quality depends on the available websites and retrieved information.
- The relevance-checking workflow supports up to three search attempts.

## 12. Future Enhancements

- Google OAuth authentication.
- Supabase user management.
- Research history and saved reports.
- Multiple LLM model support.
- PDF report generation.
- Advanced source verification.
- Multi-agent research collaboration.
- Deployment through GitHub Codespaces or cloud hosting.

## 13. Security

- Store API keys in Streamlit secrets.
- Do not upload `.streamlit/secrets.toml` to GitHub.
- Do not commit virtual environments.
- Keep private credentials out of source code.
- Use `.streamlit/secrets.toml.example` for placeholder configuration only.

## 14. Author

**Project:** Web Research AI Agent

**Technologies:** Python, LangGraph, Tavily, Ollama, Gemma 3:1B, and Streamlit.

**GitHub Repository:**

https://github.com/deepasri-thinkzons/web-research-ai-agent
