import streamlit as st

from authentication.auth import (
    get_google_login_url,
    handle_oauth_callback,
    get_authenticated_user,
    logout,
)
from utils.config import get_supabase_client, get_app_url


st.set_page_config(
    page_title="Web Research AI | Intelligence Workspace",
    page_icon="🔎",
    layout="wide",
    initial_sidebar_state="expanded",
)

st.markdown(
    """
    <style>
    @import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&display=swap');

    .stApp {
        background: linear-gradient(145deg, #08111f 0%, #101d32 55%, #0b1424 100%);
        color: #edf3ff;
        font-family: 'DM Sans', sans-serif;
    }

    [data-testid="stHeader"] {
        background: transparent;
    }

    .brand {
        font-family: 'Manrope', sans-serif;
        font-size: 1.15rem;
        font-weight: 800;
        letter-spacing: -0.04em;
        color: #f4f7ff;
    }

    .brand-mark {
        color: #71a7ff;
    }

    .eyebrow {
        color: #83aef5;
        font-size: 0.75rem;
        font-weight: 700;
        letter-spacing: 0.16em;
        text-transform: uppercase;
    }

    .hero-title {
        font-family: 'Manrope', sans-serif;
        font-size: clamp(2.3rem, 5vw, 4.2rem);
        font-weight: 800;
        line-height: 1.08;
        letter-spacing: -0.055em;
        color: #f5f8ff;
        margin: 0.7rem 0 1rem 0;
    }

    .hero-description {
        color: #a9bad3;
        font-size: 1.05rem;
        line-height: 1.8;
        max-width: 620px;
    }

    .login-panel {
        background: rgba(255,255,255,0.055);
        border: 1px solid rgba(159,190,255,0.16);
        border-radius: 22px;
        padding: 30px;
        box-shadow: 0 24px 80px rgba(0,0,0,0.22);
    }

    .login-heading {
        color: #f4f7ff;
        font-family: 'Manrope', sans-serif;
        font-size: 1.45rem;
        font-weight: 800;
    }

    .muted {
        color: #9eb0ca;
        line-height: 1.7;
    }

    .google-link {
        display: block;
        text-align: center;
        background: #f5f8ff;
        color: #17243a !important;
        border-radius: 11px;
        padding: 14px 18px;
        font-weight: 700;
        text-decoration: none !important;
        margin-top: 18px;
        transition: transform 160ms ease, background 160ms ease;
    }

    .google-link:hover {
        background: #dce9ff;
        transform: translateY(-2px);
    }

    .feature-card {
        background: rgba(255,255,255,0.045);
        border: 1px solid rgba(159,190,255,0.12);
        border-radius: 16px;
        padding: 18px;
        min-height: 125px;
    }

    .feature-title {
        color: #eaf1ff;
        font-weight: 700;
        margin-bottom: 6px;
    }

    .feature-copy {
        color: #9eb0ca;
        font-size: 0.9rem;
        line-height: 1.6;
    }

    div.stButton > button {
        border-radius: 10px;
        min-height: 46px;
        font-weight: 700;
    }

    .footer {
        color: #71839e;
        text-align: center;
        font-size: 0.78rem;
        padding-top: 35px;
    }
    </style>
    """,
    unsafe_allow_html=True,
)


def render_login():
    st.markdown(
        '<div class="brand"><span class="brand-mark">◈</span> RESEARCH / AI</div>',
        unsafe_allow_html=True,
    )

    st.write("")
    st.write("")

    left, right = st.columns([1.35, 0.85], gap="large")

    with left:
        st.markdown(
            """
            <div class="eyebrow">AI-powered research workspace</div>
            <div class="hero-title">
                Turn questions<br>
                into <span style="color:#78aaff">knowledge.</span>
            </div>
            <div class="hero-description">
                Explore the web, gather reliable sources and transform
                information into structured research reports with your
                personal AI research assistant.
            </div>
            """,
            unsafe_allow_html=True,
        )

        st.write("")
        st.write("")

        c1, c2, c3 = st.columns(3)

        with c1:
            st.markdown(
                '<div class="feature-card"><div class="feature-title">01 · Discover</div><div class="feature-copy">Search the web for relevant information.</div></div>',
                unsafe_allow_html=True,
            )

        with c2:
            st.markdown(
                '<div class="feature-card"><div class="feature-title">02 · Analyze</div><div class="feature-copy">Use AI to organize and synthesize findings.</div></div>',
                unsafe_allow_html=True,
            )

        with c3:
            st.markdown(
                '<div class="feature-card"><div class="feature-title">03 · Report</div><div class="feature-copy">Create research reports with source links.</div></div>',
                unsafe_allow_html=True,
            )

    with right:
        st.markdown(
            """
            <div class="login-panel">
                <div class="login-heading">Welcome back</div>
                <p class="muted">
                    Sign in securely to access your personal research workspace.
                </p>
                <p class="muted" style="font-size:0.82rem;">
                    Continue using your Google account.
                </p>
            """,
            unsafe_allow_html=True,
        )

        if st.button("Continue with Google", use_container_width=True):
            try:
                st.session_state.google_oauth_url = get_google_login_url(
                    supabase, app_url
                )
            except Exception as error:
                st.error(f"Unable to start Google login: {error}")

        oauth_url = st.session_state.get("google_oauth_url")

        if oauth_url:
            import html

            safe_url = html.escape(oauth_url, quote=True)

            st.markdown(
                f'<a class="google-link" href="{safe_url}" target="_self">'
                'Continue to Google →</a>',
                unsafe_allow_html=True,
            )

        st.markdown(
            """
                <p class="muted" style="font-size:0.76rem;margin-top:22px;">
                    Secure authentication powered by Supabase.
                    Your Google password is never stored in this application.
                </p>
            </div>
            """,
            unsafe_allow_html=True,
        )

    st.markdown(
        '<div class="footer">WEB RESEARCH AI · PERSONAL INTELLIGENCE WORKSPACE</div>',
        unsafe_allow_html=True,
    )


def render_dashboard(user):
    st.markdown(
        '<div class="brand"><span class="brand-mark">◈</span> RESEARCH / AI</div>',
        unsafe_allow_html=True,
    )

    st.write("")
    st.title("Your research workspace")

    user_metadata = user.user_metadata or {}
    display_name = (
        user_metadata.get("full_name")
        or user_metadata.get("name")
        or user.email
        or "Google user"
    )
    email = user.email or user_metadata.get("email") or "Email unavailable"
    avatar_url = user_metadata.get("avatar_url") or user_metadata.get("picture")

    st.markdown("### Your profile")
    avatar_column, details_column = st.columns([1, 6])
    with avatar_column:
        if avatar_url:
            st.image(avatar_url, width=72)
    with details_column:
        st.subheader(display_name)
        st.caption(email)

    st.markdown("### Welcome to Web Research AI")
    st.write(
        "Your Google authentication is working. "
        "The research agent and saved research history will be added next."
    )

    st.info("Authentication milestone completed. Research dashboard is coming next.")

    with st.sidebar:
        st.markdown("### Account")
        if avatar_url:
            st.image(avatar_url, width=64)
        st.write(display_name)
        st.caption(email)
        if st.button("Sign out", use_container_width=True):
            logout(supabase)


try:
    supabase = get_supabase_client()
    app_url = get_app_url()

    callback_completed = handle_oauth_callback(supabase, app_url)

    if callback_completed:
        st.session_state.pop("google_oauth_url", None)

    authenticated_user = get_authenticated_user(supabase)

    if authenticated_user:
        render_dashboard(authenticated_user)
    else:
        render_login()

except Exception as error:
    st.error("Application configuration error.")
    st.exception(error)

