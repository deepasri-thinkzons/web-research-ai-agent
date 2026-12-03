# Web Research AI Agent

An AI-powered web research application that searches the internet, analyzes retrieved information, and generates structured research reports using AI agents.

The application combines **Tavily Search, LangGraph, Ollama (Gemma 3), Streamlit, and Supabase** to automate the research process from query submission to report generation and history storage.

---

## 1. Project Overview

The Web Research AI Agent helps users research topics without manually visiting multiple websites and organizing information.

Users enter a research query, select a reporting style, and start the research process. The agent searches the web, processes the retrieved content, extracts important findings, and generates a structured report.

Generated research records are stored in Supabase so users can revisit previous queries and reports.

### Key Features

- Automated web research using Tavily API.
- Multi-step agent workflow using LangGraph.
- AI report generation using Gemma 3 through Ollama.
- Four reporting styles: Detailed, Conclusive, Analytical, and Combined.
- Structured workflow progress displayed in Streamlit.
- Automatic extraction of important research highlights.
- Supabase database integration for research history.
- Local development using Python virtual environment.
- No OpenAI API dependency.

---

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Main programming language |
| Streamlit | Web application interface |
| LangGraph | Research workflow orchestration |
| Tavily API | Internet search and content retrieval |
| Ollama | Local LLM runtime |
| Gemma 3:1b | AI report generation |
| Supabase | Cloud database and research history |
| Python venv | Isolated development environment |

---

## 3. System Architecture

```mermaid
flowchart TD
    A[User] --> B[Streamlit Interface]
    B --> C[Research Query]
    C --> D[LangGraph Workflow]

    D --> E[Tavily Web Search]
    E --> F[Retrieve Web Content]
    F --> G[Analyze Retrieved Information]
    G --> H[Extract Research Highlights]

    H --> I[Ollama - Gemma 3]
    I --> J[Generate Research Report]

    J --> K[Display Report]
    K --> L[Save Research Record]
    L --> M[Supabase Database]

    M --> N[Research History]
    N --> B
```

### Architecture Explanation

**1. User Interface – Streamlit**

- Accepts the research query.
- Allows users to select a reporting style.
- Displays research workflow progress.
- Shows generated reports and previous research history.

**2. Workflow Orchestration – LangGraph**

- Controls the sequence of research operations.
- Passes information between workflow nodes.
- Maintains research state during execution.
- Coordinates search, analysis, and report generation.

**3. Web Search – Tavily**

- Receives the research query.
- Searches relevant websites.
- Retrieves webpage content for further processing.

**4. AI Processing – Ollama and Gemma 3**

- Processes the retrieved research information.
- Identifies important details.
- Generates a structured report according to the selected reporting style.

**5. Database – Supabase**

- Stores completed research queries.
- Stores generated reports and highlights.
- Maintains research history for later access.

---

## 4. Research Workflow

The application follows a sequential research workflow.

```mermaid
flowchart TD
    A[Start] --> B[Enter Research Query]
    B --> C[Search the Web]
    C --> D[Retrieve Web Content]
    D --> E[Analyze Content]
    E --> F[Extract Key Highlights]
    F --> G[Select Reporting Style]
    G --> H[Generate Report using Gemma 3]
    H --> I[Display Report]
    I --> J[Save to Supabase]
    J --> K[View Research History]
    K --> L[End]
```

### Workflow Steps

| Step | Process | Description |
|---|---|---|
| 1 | Query Input | User enters a research topic |
| 2 | Web Search | Tavily searches the internet |
| 3 | Content Retrieval | Relevant webpage information is retrieved |
| 4 | Content Analysis | Retrieved information is processed |
| 5 | Highlight Extraction | Important research points are identified |
| 6 | Report Generation | Gemma 3 generates the final report |
| 7 | Report Display | Streamlit displays the generated report |
| 8 | History Storage | Supabase stores the completed research |

---

## 5. Reporting Styles

Users can choose how the AI should organize and present the research.

| Reporting Style | Description |
|---|---|
| Detailed | Provides comprehensive explanations and organized information |
| Conclusive | Focuses on important findings and final conclusions |
| Analytical | Emphasizes analysis, comparisons, and interpretation |
| Combined | Combines detailed explanations, analysis, and conclusions |

The selected reporting style is passed into the research workflow and used during report generation.

---

## 6. AI Model Integration

### Ollama

Ollama is used to run the language model locally without requiring a paid OpenAI API.

### Gemma 3:1b

Gemma 3:1b is the language model used for processing retrieved information and generating research reports.

**Model workflow:**

1. The research agent collects information from Tavily.
2. Retrieved content is prepared as model context.
3. The selected reporting style is included in the generation instructions.
4. The context and instructions are sent to Gemma 3 through Ollama.
5. The model generates the final research report.

### Model Configuration

```python
MODEL_NAME = "gemma3:1b"
```

Ollama's local API is normally available at:

```text
http://localhost:11434
```

---

## 7. Tavily Web Search Integration

Tavily is used to retrieve information from the internet.

### Search Process

1. The user submits a research query.
2. The research agent sends the query to Tavily.
3. Tavily searches relevant web pages.
4. Search results and webpage content are returned.
5. The research workflow processes the retrieved information.
6. The processed content is passed to the AI model.

### API Configuration

Create an account at:

https://tavily.com/

Generate an API key and configure it in Streamlit secrets.

---

## 8. Supabase Database Integration

Supabase is used to store research history.

The application does not require user authentication in the current implementation.

### Stored Information

| Field | Description |
|---|---|
| id | Unique research record ID |
| query | User's research query |
| report | Generated research report |
| highlights | Extracted research highlights |
| sources | Retrieved source information |
| created_at | Record creation timestamp |

### Database Structure

```mermaid
flowchart TD
    A[Streamlit Application] --> B[Supabase Client]
    B --> C[Supabase Database]
    C --> D[research_history Table]

    D --> E[Research Query]
    D --> F[Generated Report]
    D --> G[Research Highlights]
    D --> H[Source Information]
    D --> I[Created Timestamp]
```

### SQL Table Creation

Run the following SQL in the Supabase SQL Editor:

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

**Security note:** These policies allow anonymous users to read and insert research records. Research history is shared rather than private. Do not store sensitive information. Add authentication and appropriate access policies before using this configuration for private or production data.

---

## 9. Project Structure

```text
web-research-ai-agent/
│
├── agents/
│   └── research_agent.py
│
├── database/
│   └── supabase_client.py
│
├── .streamlit/
│   ├── secrets.toml
│   └── secrets.toml.example
│
├── research_app.py
├── config.py
├── requirements.txt
├── .gitignore
└── README.md
```

### Important Files

| File | Responsibility |
|---|---|
| research_app.py | Streamlit application and user interface |
| agents/research_agent.py | Research workflow and AI report generation |
| database/supabase_client.py | Supabase database operations |
| config.py | Application configuration |
| requirements.txt | Python package dependencies |
| .streamlit/secrets.toml | API keys and database configuration |

---

## 10. Installation and Setup

### Prerequisites

Install the following:

- Python 3.10 or later
- Git
- Ollama
- Visual Studio Code (recommended)

### Step 1: Clone the Repository

```powershell
git clone -b supabase https://github.com/deepasri-thinkzons/web-research-ai-agent.git

cd web-research-ai-agent
```

### Step 2: Create a Virtual Environment

```powershell
python -m venv .venv
```

### Step 3: Activate the Environment

```powershell
.venv\Scripts\Activate.ps1
```

### Step 4: Install Dependencies

```powershell
python -m pip install --upgrade pip

pip install -r requirements.txt
```

---

## 11. Ollama and Gemma Setup

### Step 1: Install Ollama

Download Ollama:

https://ollama.com/download

Install it on your computer.

### Step 2: Download Gemma 3

Open PowerShell:

```powershell
ollama pull gemma3:1b
```

### Step 3: Verify the Model

```powershell
ollama list
```

### Step 4: Test the Model

```powershell
ollama run gemma3:1b
```

Enter a simple question to verify that the model responds.

Keep Ollama running while using the application.

---

## 12. API and Database Configuration

### Tavily API Key

1. Visit https://tavily.com/
2. Create an account.
3. Generate an API key.

### Supabase Configuration

1. Visit https://supabase.com/
2. Create a Supabase project.
3. Open the project settings.
4. Copy the Project URL.
5. Obtain the Publishable Key.

### Configure Streamlit Secrets

Create the file:

```text
.streamlit/secrets.toml
```

Add the following configuration:

```toml
TAVILY_API_KEY = "YOUR_TAVILY_API_KEY"

SUPABASE_URL = "YOUR_SUPABASE_PROJECT_URL"

SUPABASE_PUBLISHABLE_KEY = "YOUR_SUPABASE_PUBLISHABLE_KEY"
```

Replace the placeholder values with your own credentials.

**Important:** Never upload the actual `secrets.toml` file to GitHub. Use placeholder values in `secrets.toml.example`. Never expose a Supabase service-role key in the application.

---

## 13. Running the Application

### Step 1: Activate the Virtual Environment

```powershell
.venv\Scripts\Activate.ps1
```

### Step 2: Start Ollama

Ensure the Ollama service is running.

If required:

```powershell
ollama serve
```

### Step 3: Start Streamlit

```powershell
python -m streamlit run research_app.py
```

### Step 4: Open the Application

Streamlit displays a local address in the terminal, normally:

```text
http://localhost:8501
```

Open the address in your browser.

### Step 5: Perform Research

1. Enter a research query.
2. Select the preferred reporting style.
3. Click the search button.
4. Follow the research workflow progress.
5. View the generated report.
6. Revisit previous research through the history section.

---

## 14. Error Handling and Troubleshooting

| Issue | Possible Solution |
|---|---|
| Ollama connection error | Ensure Ollama is running |
| Gemma model not found | Run `ollama pull gemma3:1b` |
| Tavily authentication error | Check the Tavily API key |
| Supabase connection error | Verify the project URL and publishable key |
| Supabase table error | Run the table creation SQL |
| Streamlit package error | Activate `.venv` and install requirements |
| Port already in use | Start Streamlit with another port |

To run Streamlit on another port:

```powershell
python -m streamlit run research_app.py --server.port 8502
```

---

## 15. Security Considerations

- Store API credentials in Streamlit secrets.
- Do not commit `.streamlit/secrets.toml`.
- Do not expose Supabase service-role keys.
- Use appropriate Supabase Row Level Security policies.
- The current anonymous database configuration allows shared research history.
- Do not store confidential or sensitive research queries.
- Add authentication and user-specific access policies before supporting private user data.

---

## 16. Future Enhancements

- User authentication and individual research history.
- PDF and DOCX report export.
- More advanced research filtering.
- Multiple AI model support.
- Improved report customization.
- Research analytics and visualization.
- Background research execution.
- Improved source verification and content quality checks.

---

## 17. License

This project is developed for educational purposes, AI agent experimentation, and research workflow automation.

---

## 18. Acknowledgements

- [Tavily](https://tavily.com/) – Web search and content retrieval.
- [LangGraph](https://www.langchain.com/langgraph) – Agent workflow orchestration.
- [Ollama](https://ollama.com/) – Local language model execution.
- [Google Gemma](https://ai.google.dev/gemma) – Language model.
- [Streamlit](https://streamlit.io/) – Application interface.
- [Supabase](https://supabase.com/) – Database and backend services.
