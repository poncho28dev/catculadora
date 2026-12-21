import unittest
from unittest.mock import patch
from flask import Flask
from main import verify


class BillingTest(unittest.TestCase):
    @patch("main.google.auth.default", return_value=(None, None))
    @patch("main.AuthorizedSession")
    def test_status(self, session, credentials):
        app = Flask(__name__)
        response = session.return_value.__enter__.return_value.get.return_value
        for status, state, expected in [
            (200, 0, "active"), (200, 1, "revoked"), (200, 2, "unknown"),
            (403, 1, "unknown"), (404, 1, "unknown"), (200, True, "unknown")
        ]:
            response.status_code = status
            response.json.return_value = {"purchaseState": state}
            with app.test_request_context("/", method="POST", json={"token": "sample"}) as ctx:
                self.assertEqual(verify(ctx.request)[0], expected)
