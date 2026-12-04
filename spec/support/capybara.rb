# frozen_string_literal: true

# Capybara 3.40's Chrome reset! calls Storage.clearDataForOrigin with
# origin: "*", which Chrome 158+ rejects ("* is not a valid URL").
# Fall back to clearing cookies, which is what that call does by default.
module ChromeWildcardOriginReset
  private

  def execute_cdp(cmd, params = {})
    if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
      super("Network.clearBrowserCookies")
    else
      super
    end
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeWildcardOriginReset)

Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless")
  options.add_argument("--disable-gpu")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-dev-shm-usage")
  options.add_argument("--mute-audio") # Disable audio playback in tests

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.javascript_driver = :selenium_chrome_headless
Capybara.server = :puma, {Silent: true}
