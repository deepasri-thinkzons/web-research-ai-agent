import os
import streamlit as st
from supabase import create_client


REQUIRED_RESEARCH_SECRETS = (
    "TAVILY_API_KEY",
    "GOOGLE_API_KEY",
    "SUPABASE_URL",
    "SUPABASE_PUBLISHABLE_KEY",
)


class MissingSecretError(RuntimeError):
    """Raised when a required configuration secret or environment variable is missing."""


def get_secret(key: str, default: str | None = None, required: bool = True) -> str:
    """Read a configuration value from Streamlit secrets or environment variables."""
    value = None

    try:
        if key in st.secrets:
            value = st.secrets[key]
    except Exception:
        value = None

    if value is None or not str(value).strip():
        value = os.getenv(key)

    if value is not None and str(value).strip():
        return str(value).strip()

    if default is not None:
        return default

    if required:
        raise MissingSecretError(
            f"{key} is missing. Configure it in .streamlit/secrets.toml "
            f"(or Streamlit Community Cloud Secrets) or set the {key} environment variable."
        )

    return ""


def get_missing_secrets(keys: tuple[str, ...] = REQUIRED_RESEARCH_SECRETS) -> list[str]:
    """Return a list of required configuration keys that are not set."""
    missing = []
    for key in keys:
        if not get_secret(key, default="", required=False):
            missing.append(key)
    return missing


def get_research_config() -> dict[str, str]:
    """Load and validate all credentials required for the research application."""
    missing = get_missing_secrets()
    if missing:
        keys_formatted = ", ".join(missing)
        raise MissingSecretError(
            f"Missing required configuration key(s): {keys_formatted}. "
            "Add them to .streamlit/secrets.toml, Streamlit Community Cloud Secrets, "
            "or local environment variables."
        )

    return {key: get_secret(key) for key in REQUIRED_RESEARCH_SECRETS}


def get_supabase_client():
    """
    Create one Supabase client per Streamlit browser session.
    Keeping the client in session state preserves the PKCE verifier
    during the Google OAuth redirect.
    """
    if "supabase_client" not in st.session_state:
        url = get_secret("SUPABASE_URL")
        key = get_secret("SUPABASE_PUBLISHABLE_KEY")

        st.session_state.supabase_client = create_client(url, key)

    return st.session_state.supabase_client


def get_app_url():
    return get_secret("APP_URL", default="http://localhost:8501", required=False).rstrip("/")

