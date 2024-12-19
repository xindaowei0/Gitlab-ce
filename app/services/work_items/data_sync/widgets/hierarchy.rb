# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Hierarchy < Base
        ALLOWED_PARAMS = %i[parent_work_item_id].freeze

        def after_save_commit
          return unless target_work_item.get_widget(:hierarchy)

          handle_parent_item

          # we only handle move child items, clone does not copy child items.
          return unless params[:operation] == :move

          handle_child_items
        end

        def post_move_cleanup
          work_item.child_links.each_batch do |child_links_batch|
            child_links_batch.delete_all
          end
        end

        private

        def handle_parent_item
          return unless work_item.parent_link.present?

          parent_link_attributes = work_item.parent_link.attributes.except("id").tap do |attributes|
            attributes["work_item_id"] = target_work_item.id
            attributes["namespace_id"] = target_work_item.namespace_id
            attributes["work_item_parent_id"] = params[:parent_work_item_id] if params[:parent_work_item_id].present?
          end

          WorkItems::ParentLink.create!(parent_link_attributes)
        end

        def handle_child_items
          # We only support moving child items for the issue work item type for now
          issue_type = WorkItems::Type.by_type(:issue).first
          if issue_type.id == work_item.work_item_type.id
            move_children
          else
            # relink child items to the new work item
            relink_children_to_target_work_item
          end
        end

        def relink_children_to_target_work_item
          work_item.child_links.each_batch do |child_links_batch|
            WorkItems::ParentLink.upsert_all(new_work_item_child_link(child_links_batch), unique_by: :work_item_id)
          end
        end

        def new_work_item_child_link(child_links_batch)
          child_links_batch.map do |child_link|
            child_link.attributes.except("id").tap do |link|
              link['work_item_parent_id'] = target_work_item.id
            end
          end
        end

        def move_children
          work_item.child_links.each do |link|
            ::WorkItems::DataSync::MoveService.new(
              work_item: link.work_item, target_namespace: target_work_item.namespace, current_user: current_user,
              params: { sync_data_params: { parent_work_item_id: target_work_item.id } }
            ).execute
          end
        end
      end
    end
  end
end
