import unittest

from loyalty.points import points_for_order


class PointsForOrder(unittest.TestCase):
    def test_one_point_per_full_10_baht(self):
        self.assertEqual(points_for_order(subtotal_baht=95), 9)

    def test_points_are_earned_on_what_the_customer_pays(self):
        self.assertEqual(points_for_order(subtotal_baht=250, discount_baht=50), 20)

    def test_birthday_orders_earn_double_points(self):
        self.assertEqual(points_for_order(subtotal_baht=300, birthday=True), 60)

    def test_birthday_bonus_is_capped_at_100_points(self):
        self.assertEqual(points_for_order(subtotal_baht=3000, birthday=True), 400)
