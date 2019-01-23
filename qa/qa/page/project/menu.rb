# frozen_string_literal: true

module QA
  module Page
    module Project
      class Menu < Page::Base
        include SubMenus::Common

        include SubMenus::CiCd
        include SubMenus::Issues
        include SubMenus::Operations
        include SubMenus::Repository
        include SubMenus::Settings

        view 'app/views/layouts/nav/sidebar/_project.html.haml' do
        end

        view 'app/assets/javascripts/fly_out_nav.js' do
          element :fly_out, "classList.add('fly-out-list')" # rubocop:disable QA/ElementWithPattern
        end

        def click_merge_requests
          within_sidebar do
            click_link('Merge Requests')
          end
        end

        # Check to see if this shouldn't be in the issues sub-menu
        def click_milestones
          within_sidebar do
            click_element :milestones_link
          end
        end

        def click_wiki
          within_sidebar do
            click_link('Wiki')
          end
        end

        def go_to_activity
          within_sidebar do
            click_on 'Activity'
          end
        end
      end
    end
  end
end
