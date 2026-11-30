Feature: Loyalty points at checkout

  Scenario: Customers earn 1 point per full 10 baht
    Given a latte and an americano
    When the customer checks out
    Then the customer earns 14 points

  Scenario: Points are earned on what the customer pays
    Given two lattes and a mocha
    And a 50 baht coupon
    When the customer checks out
    Then the customer earns 20 points

  Scenario: Birthday orders earn double points
    Given it is the customer's birthday
    And a latte and an americano
    When the customer checks out
    Then the customer earns 28 points

  Scenario: The birthday bonus is capped at 100 points
    Given it is the customer's birthday
    And 30 mochas
    When the customer checks out
    Then the customer earns 370 points
