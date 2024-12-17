# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Hierarchy < Base
        def after_save_commit
          return unless target_work_item.get_widget(:hierarchy)

          copy_work_item_parent
        end

        def post_move_cleanup
          delete_work_item_parent
        end

        private

        def copy_work_item_parent
          return unless work_item.parent_link.present?

          parent_link_attibutes = work_item.parent_link.attributes.except("id", "work_item_id").tap do |attributes|
            attributes["work_item_id"] = target_work_item.id
            attributes["namespace_id"] = target_work_item.namespace_id
          end

          WorkItems::ParentLink.create!(parent_link_attibutes)
        end

        def delete_work_item_parent
          return unless work_item.parent_link.present?

          work_item.parent_link.destroy!
        end
      end
    end
  end
end
