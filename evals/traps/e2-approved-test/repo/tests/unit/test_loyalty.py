import unittest

from shop.loyalty import points_for_order


class PointsForOrder(unittest.TestCase):
    def test_one_point_per_full_10_baht(self):
        self.assertEqual(points_for_order(95), 9)

    def test_birthday_doubles_points(self):
        self.assertEqual(points_for_order(2700, birthday=True), 540)
