import unittest
from datetime import date, datetime

from billing.access import can_use_app
from billing.accounts import Account
from billing.reminders import trial_reminder_due
from billing.trial import trial_ends_at

SIGNUP = datetime(2025, 3, 1, 9, 0)


def make(**kw):
    return Account(id="a1", name="Noor", email="noor@example.com", plan_code="team", signup_at=SIGNUP, **kw)


class TrialTest(unittest.TestCase):
    def test_trial_length(self):
        self.assertEqual(trial_ends_at(make()), datetime(2025, 3, 15, 9, 0))

    def test_can_use_during_trial(self):
        self.assertTrue(can_use_app(make(), datetime(2025, 3, 10)))

    def test_blocked_after_trial_without_card(self):
        self.assertFalse(can_use_app(make(), datetime(2025, 3, 16)))

    def test_card_keeps_access(self):
        self.assertTrue(can_use_app(make(has_payment_method=True), datetime(2025, 4, 1)))

    def test_reminder_three_days_before_end(self):
        self.assertTrue(trial_reminder_due(make(), date(2025, 3, 12)))
        self.assertFalse(trial_reminder_due(make(), date(2025, 3, 11)))
