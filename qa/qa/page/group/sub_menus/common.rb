# frozen_string_literal: true

module QA
  module Page
    module Group
      module SubMenus
        module Common
          def self.included(base)
            base.class_eval do
              view 'app/views/layouts/nav/sidebar/_group.html.haml' do
                element :group_sidebar
                element :group_sidebar_submenu
                element :group_settings_item
              end
            end
          end

          def hover_settings
            within_sidebar do
              find_element(:group_settings_item).hover
              yield
            end
          end

          def within_sidebar
            within_element(:group_sidebar) do
              yield
            end
          end

          def within_submenu
            within_element(:group_sidebar_submenu) do
              yield
            end
          end
        end
      end
    end
  end
end
