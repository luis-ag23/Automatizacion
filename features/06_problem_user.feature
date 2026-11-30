@integrity @visual-regression
Feature: Problem user visual regression and defect validation
  In order to identify UI anomalies and broken assets
  As a QA Automation Engineer
  I want to verify defective user experiences such as problem_user

  Scenario: TC-15 - Verify that problem user produces broken dog images in catalog
    Given I am logged in as "problem_user"
    When I inspect the product image assets in the catalog
    Then broken image references such as "sl-404" should be detected
