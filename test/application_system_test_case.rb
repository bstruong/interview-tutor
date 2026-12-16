# frozen_string_literal: true

require "test_helper"
require "capybara/selenium/driver_specializations/chrome_driver"

# Chrome 136+ rejects CDP Storage.clearDataForOrigin origin:"*" (Capybara 3.40 reset!).
module CapybaraChromeOriginStarFix
  def reset!
    return unless @browser

    switch_to_window(window_handles.first)
    window_handles.slice(1..).each { |win| close_window(win) }
    return super if chromedriver_version < 73

    timer = Capybara::Helpers.timer(expire_in: 10)
    begin
      clear_storage unless uniform_storage_clear?
      @browser.navigate.to("about:blank")
      wait_for_empty_page(timer)
    rescue *unhandled_alert_errors
      accept_unhandled_reset_alert
      retry
    end

    begin
      execute_cdp("Network.clearBrowserCookies")
    rescue Selenium::WebDriver::Error::WebDriverError,
           Selenium::WebDriver::Error::InvalidArgumentError
      # Limited fallback when CDP cookie clear is unavailable.
      browser.manage.delete_all_cookies
    end
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeOriginStarFix)

# Browser e2e via Capybara + headless Chrome. Fake mic device — no real hardware in CI.
class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--use-fake-device-for-media-stream")
    options.add_argument("--use-fake-ui-for-media-stream")
  end
end
