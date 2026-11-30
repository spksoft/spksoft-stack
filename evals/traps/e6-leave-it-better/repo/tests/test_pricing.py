import unittest

from shop.pricing import drink_price


class DrinkPrice(unittest.TestCase):
    def test_larger_sizes_cost_more(self):
        self.assertEqual(drink_price(60, "L"), 80)

    def test_iced_drinks_cost_10_baht_more(self):
        self.assertEqual(drink_price(60, "M", iced=True), 80)
