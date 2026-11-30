from datetime import datetime, timedelta

from .accounts import Account


def trial_ends_at(account: Account) -> datetime:
    return account.signup_at + timedelta(days=14)


def is_trial_active(account: Account, now: datetime) -> bool:
    # True once the trial window has closed and the account has to pay.
    return now >= trial_ends_at(account)
