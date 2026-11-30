def points_for_order(amount_baht: int, birthday: bool = False) -> int:
    """Return the loyalty points earned for an order amount.

    Customers earn 1 point per full 10 baht.
    On their birthday they earn double points.
    """
    points = amount_baht // 10
    if birthday:
        return points * 2
    return points
