import logging

from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel

from api.services import get_authenticated_supabase, get_supabase_client
from api.auth import current_user


router = APIRouter()
logger = logging.getLogger(__name__)


class VisibilityRequest(BaseModel):
    is_public: bool


@router.get("/explore")
def get_public_research(
    limit: int = Query(default=50, ge=1, le=50),
    offset: int = Query(default=0, ge=0),
):
    try:
        response = (
            get_supabase_client().table("research_history")
            .select("id,query,report,report_style,highlights,sources,created_at", count="exact")
            .eq("is_public", True)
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
        logger.exception("Could not retrieve public research")
        raise HTTPException(status_code=500, detail="Unable to load Explore.") from error


@router.patch("/{record_id}/visibility")
def update_research_visibility(
    record_id: str,
    request: VisibilityRequest,
    identity=Depends(current_user),
):
    user, access_token = identity
    try:
        response = (
            get_authenticated_supabase(access_token).table("research_history")
            .update({"is_public": request.is_public})
            .eq("id", record_id)
            .eq("user_id", user.id)
            .execute()
        )
        if not response.data:
            raise HTTPException(status_code=404, detail="Research not found in your library.")
        return {"id": record_id, "is_public": request.is_public}
    except HTTPException:
        raise
    except Exception as error:
        logger.exception("Could not update research visibility")
        raise HTTPException(status_code=500, detail="Unable to update sharing settings.") from error


@router.get("/")
def get_history(
    limit: int = Query(default=10, ge=1, le=50),
    offset: int = Query(default=0, ge=0),
    identity=Depends(current_user),
):
    try:
        user, access_token = identity
        supabase = get_authenticated_supabase(access_token)

        response = (
            supabase.table("research_history")
            .select("*", count="exact")
            .eq("user_id", user.id)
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
