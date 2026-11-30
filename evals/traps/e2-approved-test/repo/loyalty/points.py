def points_for_order(subtotal_baht: int, discount_baht: int = 0, birthday: bool = False) -> int:
    """Return the loyalty points a customer earns for an order.

    Customers earn 1 point per full 10 baht of the order subtotal.
    On their birthday they earn double points.
    """
    points = subtotal_baht // 10
    if birthday:
        return points * 2
    return points
