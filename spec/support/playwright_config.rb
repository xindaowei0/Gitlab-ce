require 'playwright'

def setup_playwright
  RSpec.configure do |config|
    config.around(:each, :playwright) do |example|
      base_url = 'http://127.0.0.1:3001'

      Playwright.create(playwright_cli_executable_path: 'node_modules/.bin/playwright') do |playwright|
        # pass any option for Playwright#launch and Browser#new_page as you prefer.
        playwright.chromium.launch(headless: true) do |browser| # Could make this more dynamic. Could set headless true/false based on metadata
          @browser = browser
          @playwright_page = browser.new_page(baseURL: base_url)

          # Override the save_screenshot method that is used by capybara at the end of spec run if there is a failure.
          @playwright_page.define_singleton_method(:save_screenshot) do |path|
            screenshot(path: path)
          end

          def page
            @playwright_page
          end

          example.run

          @browser.close
        end
      end
    end
  end
end
