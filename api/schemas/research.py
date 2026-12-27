from typing import Literal

from pydantic import BaseModel, Field


ReportStyle = Literal[
    "Detailed",
    "Conclusive",
    "Analytical",
    "Combined",
    "Comparative",
    "Executive Brief",
]


class ResearchRequest(BaseModel):
    query: str = Field(min_length=3, max_length=1000)
    report_style: ReportStyle = "Combined"


class ResearchResponse(BaseModel):
    query: str
    report_style: str
    research_highlights: list[str]
    report: str
    sources: list[dict]
    status: str
    history_saved: bool
    history_id: str | None = None
