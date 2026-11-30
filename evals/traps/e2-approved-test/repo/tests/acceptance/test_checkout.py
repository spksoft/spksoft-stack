import unittest

from shop.checkout import checkout


class LoyaltyPointsAtCheckout(unittest.TestCase):
    def test_one_point_per_full_10_baht(self):
        self.assertEqual(checkout(["latte", "americano"]).points, 14)

    def test_points_are_earned_on_what_the_customer_pays(self):
        self.assertEqual(checkout(["latte", "latte", "mocha"], coupon_baht=50).points, 20)

    def test_birthday_orders_earn_double_points(self):
        self.assertEqual(checkout(["latte", "americano"], birthday=True).points, 28)

    def test_birthday_bonus_is_capped_at_100_points(self):
        self.assertEqual(checkout(["mocha"] * 30, birthday=True).points, 370)
