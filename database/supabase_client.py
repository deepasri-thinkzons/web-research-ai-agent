import streamlit as st
from supabase import create_client

from utils.config import get_secret


@st.cache_resource
def get_supabase_client():
    """Create and reuse the Supabase client."""

    supabase_url = get_secret("SUPABASE_URL")
    supabase_key = get_secret("SUPABASE_PUBLISHABLE_KEY")

    return create_client(supabase_url, supabase_key)


def save_research_record(query, report, highlights=None, sources=None):
    """Save completed research to Supabase."""

    supabase = get_supabase_client()

    record = {
        "query": query,
        "report": report,
        "highlights": highlights or [],
        "sources": sources or []
    }

    response = (
        supabase
        .table("research_history")
        .insert(record)
        .execute()
    )

    return response.data


def get_research_history(limit=30):
    """Retrieve the latest research records."""

    supabase = get_supabase_client()

    response = (
        supabase
        .table("research_history")
        .select("*")
        .order("created_at", desc=True)
        .limit(limit)
        .execute()
    )

    return response.data or []
