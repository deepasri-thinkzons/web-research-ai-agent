import streamlit as st


def get_google_login_url(supabase, app_url):
    response = supabase.auth.sign_in_with_oauth({
        "provider": "google",
        "options": {
            "redirect_to": app_url
        }
    })
    return response.url


def handle_oauth_callback(supabase, app_url):
    params = st.query_params.to_dict()

    if params.get("error"):
        st.error(
            params.get("error_description")
            or params.get("error")
        )
        st.query_params.clear()
        return False

    auth_code = params.get("code")

    if not auth_code:
        return False

    try:
        # Exchange the Google OAuth authorization code for a session.
        supabase.auth.exchange_code_for_session({
            "auth_code": auth_code
        })

        st.query_params.clear()
        return True

    except Exception as error:
        st.error(f"Google authentication failed: {error}")
        return False


def get_authenticated_user(supabase):
    try:
        response = supabase.auth.get_user()
        return response.user
    except Exception:
        return None


def logout(supabase):
    try:
        supabase.auth.sign_out()
    finally:
        st.session_state.pop("supabase_client", None)
        st.session_state.pop("google_oauth_url", None)
        st.rerun()
