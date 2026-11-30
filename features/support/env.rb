require 'capybara'
require 'capybara/cucumber'
require 'rspec/expectations'
require 'selenium-webdriver'
require 'capybara/selenium/driver'
require_relative '../step_definitions/saucedemoPage'

World(RSpec::Matchers)

Selenium::WebDriver.logger.level = :error

# Chrome 158+ rejects the CDP call with origin '*' used by Capybara 3.40 in
# reset!, so we keep the same cleanup without that command.
module Capybara::Selenium::Driver::ChromeDriver
  def reset!
    return unless @browser

    clear_storage
    @browser.manage.delete_all_cookies
  end
end

Capybara.register_driver :saucedemo_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--window-size=1600,1000')
  options.add_argument('--window-position=0,0')
  options.add_argument('--disable-gpu')
  options.add_argument('--no-sandbox')
  options.add_argument('--headless=new') if ENV['HEADLESS'] == 'true'
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.default_driver = :saucedemo_chrome
Capybara.default_max_wait_time = 10

Before do
  @app = SauceDemoPage.new
  @app.clean_state
end
