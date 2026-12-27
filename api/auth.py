from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from api.services import get_supabase_client

_bearer = HTTPBearer(auto_error=False)


def current_user(credentials: HTTPAuthorizationCredentials = Depends(_bearer)):
    if credentials is None:
        raise HTTPException(status_code=401, detail="Sign in to access your research.")
    try:
        response = get_supabase_client().auth.get_user(credentials.credentials)
        if response.user is None:
            raise ValueError("No user in token")
        return response.user, credentials.credentials
    except Exception as error:
        raise HTTPException(status_code=401, detail="Your session is invalid or expired.") from error
