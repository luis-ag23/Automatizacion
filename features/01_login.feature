Feature: Login
  In order to buy products online
  As a Swag Labs shopper
  I want to sign in with my credentials

@smoke
  Scenario: Successful login with a standard user
    Given I am on the login page
    When I log in as "standard_user" with password "secret_sauce"
    Then I should see the Products page
    And the shopping cart badge should not be displayed

@validation
  Scenario Outline: Login validation errors
    Given I am on the login page
    When I log in as "<user>" with password "<password>"
    Then I should see the error message "<error>"

    Examples:
      | user            | password      | error                                                                 |
      | locked_out_user | secret_sauce  | Epic sadface: Sorry, this user has been locked out.                    |
      | standard_user   | wrong_password| Epic sadface: Username and password do not match any user in this service |
      |                 | secret_sauce  | Epic sadface: Username is required                                     |

@validation
  Scenario: Login without a password
    Given I am on the login page
    When I log in as "standard_user" with password ""
    Then I should see the error message "Epic sadface: Password is required"
