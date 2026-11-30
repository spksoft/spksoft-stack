import unittest
from datetime import datetime, timedelta

from billing.plans import refund_allowed


class RefundTest(unittest.TestCase):
    def test_window(self):
        paid = datetime(2025, 3, 1)
        self.assertTrue(refund_allowed(paid, paid + timedelta(days=14)))
        self.assertFalse(refund_allowed(paid, paid + timedelta(days=15)))
