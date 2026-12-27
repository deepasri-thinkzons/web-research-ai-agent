from functools import lru_cache

from supabase import create_client
from utils.config import get_secret


@lru_cache(maxsize=1)
def get_supabase_client():
    url = get_secret("SUPABASE_URL")
    key = get_secret("SUPABASE_PUBLISHABLE_KEY")
    return create_client(url, key)


def get_authenticated_supabase(access_token: str):
    """Create a request-scoped client that applies the user's JWT to PostgREST."""
    url = get_secret("SUPABASE_URL")
    key = get_secret("SUPABASE_PUBLISHABLE_KEY")
    client = create_client(url, key)
    client.postgrest.auth(access_token)
    return client


def get_research_credentials():
    return {
        "tavily_api_key": get_secret("TAVILY_API_KEY"),
        "google_api_key": get_secret("GOOGLE_API_KEY"),
    }
