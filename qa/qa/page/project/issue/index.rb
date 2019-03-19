module QA
  module Page
    module Project
      module Issue
        class Index < Page::Base
          view 'app/views/projects/issues/_issue.html.haml' do
            element :issue_link, 'link_to issue.title' # rubocop:disable QA/ElementWithPattern
          end

          # Not in use
          def click_issue_link(title)
            click_link(title)
          end
        end
      end
    end
  end
end
