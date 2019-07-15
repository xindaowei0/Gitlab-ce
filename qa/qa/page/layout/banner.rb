# frozen_string_literal: true

module QA
  module Page
    module Layout
      class Banner < Page::Base
        view 'app/views/layouts/header/_read_only_banner.html.haml' do
          element :flash_notice_content
        end

        def has_notice?(message)
          page.within_element(:flash_notice_content) do
            !!find('span', text: message)
          end
        end
      end
    end
  end
end
