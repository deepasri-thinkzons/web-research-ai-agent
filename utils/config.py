import streamlit as st
from supabase import create_client


def get_supabase_client():
    """
    Create one Supabase client per Streamlit browser session.
    Keeping the client in session state preserves the PKCE verifier
    during the Google OAuth redirect.
    """
    if "supabase_client" not in st.session_state:
        url = st.secrets["SUPABASE_URL"]
        key = st.secrets["SUPABASE_PUBLISHABLE_KEY"]

        st.session_state.supabase_client = create_client(url, key)

    return st.session_state.supabase_client


def get_app_url():
    return st.secrets.get("APP_URL", "http://localhost:8501").rstrip("/")
