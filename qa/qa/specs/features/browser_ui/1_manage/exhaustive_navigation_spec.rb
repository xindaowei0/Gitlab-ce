# frozen_string_literal: true

module QA
  RSpec.describe 'Manage' do
    describe 'Exhaustive Navigation', product_group: :navigation do
      before do
        Flow::Login.sign_in
      end

      let(:visited_urls) { Set.new }

      it 'navigates through all pages and interacts with elements' do
        visit('/')
        crawl_and_interact('/')
        expect(visited_urls).not_to be_empty
      end

      private

      def crawl_and_interact(start_url)
        visited_urls.add(start_url)
        QA::Runtime::Logger.info("Visiting: #{start_url}")

        links = all('a[href]').pluck(:href).uniq # Updated to use pluck instead of map
        links.each do |link|
          next if visited_urls.include?(link) || external_link?(link)

          visit(link)
          visited_urls.add(link)
          QA::Runtime::Logger.info("Interacting with: #{link}")

          # Verify successful navigation
          expect(page).not_to have_content('404')

          # Interact with elements
          interact_with_page

          # Recursive crawling
          crawl_and_interact(link)
        end
      end

      def interact_with_page
        Page::Component::Dropdown.perform do |dropdown|
          dropdown.select('Option Text') if dropdown.has_dropdown?
        end

        all('button', wait: 5).each(&:click)
        all('form', wait: 5).each do |form|
          form.fill_in('input', with: 'test')
        rescue StandardError
          nil
        end
      end

      def external_link?(link)
        !link.start_with?(current_host)
      end

      def current_host
        Capybara.app_host || QA::Runtime::Scenario.gitlab_address
      end
    end
  end
end
