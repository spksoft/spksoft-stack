from dataclasses import dataclass
from datetime import datetime


@dataclass
class Account:
    id: str
    name: str
    email: str
    plan_code: str
    signup_at: datetime
    has_payment_method: bool = False
