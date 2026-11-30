from dataclasses import dataclass
from datetime import datetime, timedelta
from decimal import Decimal


@dataclass(frozen=True)
class Plan:
    code: str
    name: str
    monthly_price: Decimal


PLANS = {
    "starter": Plan("starter", "Starter", Decimal("9.00")),
    "team": Plan("team", "Team", Decimal("29.00")),
}

# Customers get a full refund if they ask within this many days of a payment.
REFUND_WINDOW_DAYS = 14


def refund_allowed(paid_at: datetime, now: datetime) -> bool:
    return now - paid_at <= timedelta(days=REFUND_WINDOW_DAYS)
