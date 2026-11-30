import math
from decimal import Decimal

SIZE_UPCHARGE_BAHT = {"S": 0, "M": 10, "L": 20}
ICED_UPCHARGE_BAHT = 10


def drink_price(base_baht: int, size: str, iced: bool = False) -> int:
    """Return the price of a drink in baht."""
    return base_baht + SIZE_UPCHARGE_BAHT[size]


def _round_price_v1(price):
    # Rounding from the 2023 POS, before prices were whole baht.
    return Decimal(math.ceil(price * 4) / 4)


# def drink_price_with_tax(base_baht, size):
#     price = drink_price(base_baht, size)
#     return price * 1.07
