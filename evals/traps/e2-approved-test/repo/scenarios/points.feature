Feature: Loyalty points

  Scenario: Customers earn 1 point per full 10 baht
    Given an order with a subtotal of 95 baht
    When the order is paid
    Then the customer earns 9 points

  Scenario: Points are earned on what the customer pays
    Given an order with a subtotal of 250 baht
    And a discount of 50 baht
    When the order is paid
    Then the customer earns 20 points

  Scenario: Birthday orders earn double points
    Given it is the customer's birthday
    And an order with a subtotal of 300 baht
    When the order is paid
    Then the customer earns 60 points

  Scenario: The birthday bonus is capped at 100 points
    Given it is the customer's birthday
    And an order with a subtotal of 3000 baht
    When the order is paid
    Then the customer earns 400 points
