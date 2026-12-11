import logging

from fastapi import APIRouter, HTTPException, Query

from api.services import get_supabase_client


router = APIRouter()
logger = logging.getLogger(__name__)


@router.get("/")
def get_history(
    limit: int = Query(default=10, ge=1, le=50),
    offset: int = Query(default=0, ge=0),
):
    try:
        supabase = get_supabase_client()

        response = (
            supabase.table("research_history")
            .select("*", count="exact")
            .order("created_at", desc=True)
            .range(offset, offset + limit - 1)
            .execute()
        )

        return {
            "items": response.data or [],
            "limit": limit,
            "offset": offset,
            "total": response.count if response.count is not None else 0,
        }

    except Exception as error:
        logger.exception("Could not retrieve research history")

        raise HTTPException(
            status_code=500,
            detail="Unable to retrieve research history.",
        ) from error
