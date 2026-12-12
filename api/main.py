from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api.routes import research, history

app = FastAPI(
    title="Web Research AI Agent API",
    description="API for the existing LangGraph Web Research Agent",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def root():
    return {
        "application": "Web Research AI Agent",
        "status": "running",
        "docs": "/docs",
    }

@app.get("/health")
def health():
    return {
        "status": "healthy",
        "service": "FastAPI",
    }

app.include_router(research.router, prefix="/research", tags=["Research"])
app.include_router(history.router, prefix="/history", tags=["History"])
