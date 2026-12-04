require 'fileutils'
require_relative '../step_definitions/saucedemoPage'

Before do
  @app = SauceDemoPage.new
  @app.clean_state
end

After do |scenario|
  next unless scenario.failed?

  begin
    folder = File.join('reports', 'screenshots')
    FileUtils.mkdir_p(folder)
    name = scenario.name.gsub(/[^0-9A-Za-z._-]+/, '_')[0, 80]
    path = File.join(folder, "#{name}-#{Time.now.strftime('%Y%m%d-%H%M%S')}.png")
    page.save_screenshot(path)
    info_path = path.sub(/\.png\z/, '.txt')
    form_state = begin
      page.evaluate_script(<<~JS)
        (() => {
          const username = document.querySelector('[data-test="username"]');
          const password = document.querySelector('[data-test="password"]');
          const hasReact = (el) => !!el && Object.keys(el).some(
            (key) => key.startsWith('__reactFiber$') || key.startsWith('__reactProps$')
          );
          return {
            username: username ? username.value : null,
            password_length: password ? password.value.length : null,
            username_react: hasReact(username),
            password_react: hasReact(password),
            ready_state: document.readyState
          };
        })()
      JS
    rescue StandardError
      'no disponible'
    end
    info = {
      url: page.current_url,
      form_state: form_state,
      body: page.evaluate_script('document.body ? document.body.innerText : ""')
    }
    File.write(info_path, info.map { |key, value| "#{key}:\n#{value}\n" }.join("\n"))
    warn "Screenshot saved to #{path}"
  rescue StandardError => e
    warn "Could not save a screenshot: #{e.message}"
  end
end
