"""Optional HTTPS handler for Catculadora Pro (Google Cloud Functions)."""
from urllib.parse import quote

import google.auth
from google.auth.transport.requests import AuthorizedSession
from requests import RequestException

BASE = ("https://androidpublisher.googleapis.com/androidpublisher/v3/applications/"
        "com.poncho28dev.catculadora/purchases/products/catculadora_pro/tokens/")


def decision(receipt):
    if not isinstance(receipt, dict) or receipt.get("productId", "catculadora_pro") != "catculadora_pro":
        return "unknown"
    state = receipt.get("purchaseState")
    if type(state) is not int:
        return "unknown"
    return {0: "active", 1: "revoked"}.get(state, "unknown")


def verify(request):
    headers = {"Cache-Control": "no-store"}
    if request.method != "POST" or not 0 < (request.content_length or 0) <= 8192:
        return "unknown", 400, headers
    body = request.get_json(silent=True)
    token = body.get("token") if isinstance(body, dict) else None
    if not isinstance(token, str) or not token or token in (".", ".."):
        return "unknown", 400, headers
    try:
        credentials, _ = google.auth.default(
            scopes=["https://www.googleapis.com/auth/androidpublisher"])
        with AuthorizedSession(credentials) as client:
            response = client.get(BASE + quote(token, safe=""), timeout=5,
                                  allow_redirects=False)
            if response.status_code == 200:
                return decision(response.json()), 200, headers
    except (RequestException, ValueError, google.auth.exceptions.GoogleAuthError):
        pass
    return "unknown", 503, headers
