from .accounts import Account
from .plans import PLANS
from .trial import trial_ends_at


def welcome_email(account: Account) -> str:
    ends = trial_ends_at(account)
    plan = PLANS[account.plan_code]
    return (
        f"Hi {account.name},\n\n"
        f"Your 14-day free trial of the {plan.name} plan has started. "
        f"It runs until {ends:%d %B %Y}. No card needed until then.\n"
    )


def reminder_email(account: Account) -> str:
    ends = trial_ends_at(account)
    return (
        f"Hi {account.name},\n\nYour free trial ends on {ends:%d %B %Y}. "
        "Add a card to keep your workspace.\n"
    )
