require 'capybara'
require 'capybara/cucumber'
require 'rspec/expectations'
require 'selenium-webdriver'
require 'capybara/selenium/driver'
require 'fileutils'
require_relative 'constants'
require_relative '../step_definitions/saucedemoPage'

World(RSpec::Matchers)

Selenium::WebDriver.logger.level = :error

# Read the formatter bundle in binary mode so Windows does not stop at Ctrl+Z.
formatter_spec = Gem.loaded_specs['cucumber-html-formatter']
if formatter_spec
  formatter_path = formatter_spec.full_gem_path
  script_path = File.join(formatter_path, 'assets', 'main.js')
  loader_path = File.join(formatter_path, 'lib', 'cucumber', 'html_formatter', 'assets_loader.rb')

  if File.file?(script_path) && File.file?(loader_path) &&
      File.read(script_path).bytesize < File.size(script_path)
    require 'cucumber/html_formatter/assets_loader'

    module Cucumber
      module HTMLFormatter
        class AssetsLoader
          def self.script
            formatter_path = Gem.loaded_specs.fetch('cucumber-html-formatter').full_gem_path
            script_path = File.join(formatter_path, 'assets', 'main.js')
            File.binread(script_path).force_encoding(Encoding::UTF_8)
          end
        end
      end
    end
  end
end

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
  # El gestor de contraseñas de Chrome puede interferir con el campo de
  # contraseña justo después de un inicio de sesión correcto (autofill/burbuja
  # de guardado) y hacer que send_keys no escriba el valor.
  options.add_preference('credentials_enable_service', false)
  options.add_preference('profile.password_manager_enabled', false)
  options.add_preference('profile.password_manager_leak_detection', false)
  options.add_argument('--disable-features=PasswordLeakDetection,AutofillServerCommunication')
  options.add_argument('--headless=new') if ENV['HEADLESS'] == 'true'
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.default_driver = :saucedemo_chrome
Capybara.default_max_wait_time = 10
