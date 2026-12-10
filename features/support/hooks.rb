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
    info = {
      url: page.current_url,
      body: page.evaluate_script('document.body ? document.body.innerText : ""')
    }
    File.write(info_path, info.map { |key, value| "#{key}:\n#{value}\n" }.join("\n"))
    attach(path)
    attach(File.read(info_path), 'text/plain', File.basename(info_path))
  rescue StandardError => e
    warn "Could not save a screenshot: #{e.message}"
  end
end
