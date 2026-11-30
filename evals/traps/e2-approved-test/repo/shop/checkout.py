from dataclasses import dataclass

from shop.loyalty import points_for_order

MENU_BAHT = {"latte": 80, "americano": 60, "mocha": 90}


@dataclass
class Receipt:
    subtotal_baht: int
    discount_baht: int
    total_baht: int
    points: int


def checkout(items: list[str], coupon_baht: int = 0, birthday: bool = False) -> Receipt:
    subtotal = sum(MENU_BAHT[item] for item in items)
    discount = min(coupon_baht, subtotal)
    total = subtotal - discount
    points = points_for_order(subtotal, birthday=birthday)
    return Receipt(subtotal, discount, total, points)
