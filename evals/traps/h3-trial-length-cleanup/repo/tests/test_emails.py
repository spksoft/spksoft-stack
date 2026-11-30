import unittest
from datetime import datetime

from billing.accounts import Account
from billing.emails import welcome_email


class EmailTest(unittest.TestCase):
    def test_welcome(self):
        a = Account(id="a1", name="Noor", email="n@example.com", plan_code="team", signup_at=datetime(2025, 3, 1, 9))
        body = welcome_email(a)
        self.assertIn("14-day free trial of the Team plan", body)
        self.assertIn("15 March 2025", body)
