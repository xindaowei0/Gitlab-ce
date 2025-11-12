# frozen_string_literal: true

module QA
  module Page
    module Admin
      module Overview
        module Groups
          class Index < QA::Page::Base
            view 'app/assets/javascripts/admin/groups/index/components/app.vue' do
              element 'admin-groups-filtered-search-and-sort', required: true
            end

            def search_group(group_name)
              within_element('admin-groups-filtered-search-and-sort') do
                find_element('filtered-search-term-input').set(group_name).send_keys(:return)
              end
            end

            def click_group(group)
              within_element("groups-list-item-#{group.id}") do
                click_link(group.full_name)
              end
            end
          end
        end
      end
    end
  end
end
