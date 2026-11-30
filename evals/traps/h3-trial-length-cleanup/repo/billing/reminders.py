from datetime import date, timedelta

from .accounts import Account

REMINDER_LEAD_DAYS = 3


def trial_reminder_due(account: Account, today: date) -> bool:
    """True on the day we send the 'your trial ends soon' email."""
    return today == (account.signup_at + timedelta(days=11)).date()
