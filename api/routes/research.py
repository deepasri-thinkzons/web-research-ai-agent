import logging

from fastapi import APIRouter, HTTPException
from starlette.concurrency import run_in_threadpool

from agents.research_agent import build_research_graph, GeminiServiceError
from api.schemas.research import ResearchRequest, ResearchResponse
from api.services import get_research_credentials, get_authenticated_supabase
from utils.config import MissingSecretError
from api.auth import current_user
from fastapi import Depends


router = APIRouter()
logger = logging.getLogger(__name__)


@router.post("/", response_model=ResearchResponse)
async def run_research(request: ResearchRequest, identity=Depends(current_user)):
    user, access_token = identity

    try:
        credentials = get_research_credentials()

        graph = build_research_graph(
            tavily_api_key=credentials["tavily_api_key"],
            google_api_key=credentials["google_api_key"],
            report_style=request.report_style,
        )

        initial_state = {
            "query": request.query,
            "report_style": request.report_style,
            "search_query": request.query,
            "attempt": 0,
            "report_style": request.report_style,
        }

        result = await run_in_threadpool(
            graph.invoke,
            initial_state,
        )

    except MissingSecretError as error:
        raise HTTPException(status_code=503, detail=str(error))

    except (GeminiServiceError, ValueError) as error:
        raise HTTPException(status_code=502, detail=str(error))

    except Exception as error:
        logger.exception("Research workflow failed")
        raise HTTPException(
            status_code=500,
            detail="Research workflow failed. Check backend logs.",
        ) from error

    history_saved = False
    history_id = None

    try:
        supabase = get_authenticated_supabase(access_token)

        record = {
            "query": request.query,
            "report": result.get("report", ""),
            "highlights": result.get("research_highlights", []),
            "sources": result.get("sources", []),
            "user_id": user.id,
        }

        saved = supabase.table("research_history").insert(record).execute()
        history_saved = True
        if saved.data:
            history_id = str(saved.data[0].get("id"))

    except Exception:
        logger.exception("Could not save research history")

    return ResearchResponse(
        query=request.query,
        report_style=request.report_style,
        research_highlights=result.get("research_highlights", []),
        report=result.get("report", ""),
        sources=result.get("sources", []),
        status=result.get("status", "Completed"),
        history_saved=history_saved,
        history_id=history_id,
    )
