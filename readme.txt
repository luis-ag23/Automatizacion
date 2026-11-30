Setup (verified on Windows)
===========================
Same pinned versions used in the example project (Ruby 3.0.2 + Devkit):

gem install cucumber -v 9.2.1 --no-document
gem install capybara -v 3.40.0 --no-document
gem install selenium-webdriver -v 4.26.0 --no-document
gem install rspec -v 3.13.2 --no-document

Google Chrome must be installed (Selenium WebDriver drives it).

Run all 15 scenarios
====================
...\Automatizacion>cucumber features --publish-quiet

Run one feature file
====================
...\Automatizacion>cucumber features\01_login.feature --publish-quiet

Run the scenarios tagged @smoke
================================
...\Automatizacion>cucumber features -t '@smoke' --publish-quiet

Run in headless mode (Chrome is visible by default)
===================================================
...\Automatizacion>$env:HEADLESS='true'; cucumber features --publish-quiet

The browser opens at 1600x1000 in the top-left corner. Do not move or click
the Chrome window while the scenarios are running.

Export results to an HTML report
================================
...\Automatizacion>cucumber features --publish-quiet -f html -o reports\reportExecution.html

Site under test: https://www.saucedemo.com/
Credentials: standard_user / secret_sauce (see the login page for the other users)

Structure (same style as the sample project)
=============================================
features\*.feature                 Gherkin scenarios (15 in total)
features\step_definitions\*Steps.rb  Cucumber step definitions + RSpec expectations
features\step_definitions\saucedemoPage.rb  Page object with locators and actions
features\support\env.rb            Capybara/Selenium setup and Before hook
reports\                           Generated HTML reports
