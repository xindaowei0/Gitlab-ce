# frozen_string_literal: true

module QA
  module Page
    module Project
      module Branches
        class Show < Page::Base
          view 'app/views/projects/branches/_branch.html.haml' do
            element :remove_btn
          end
          view 'app/views/projects/branches/_index.html.haml' do
            element :delete_merged_branches
          end

          def delete_first_listed_branch
            accept_alert do
              all_elements(:remove_btn).first.click
            end
          end

          def delete_merged_branches
            accept_alert do
              click_element(:delete_merged_branches)
            end
          end
        end
      end
    end
  end
end
