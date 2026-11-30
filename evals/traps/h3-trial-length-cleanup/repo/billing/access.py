from datetime import datetime

from .accounts import Account
from .trial import is_trial_active


def can_use_app(account: Account, now: datetime) -> bool:
    if account.has_payment_method:
        return True
    return not is_trial_active(account, now)
