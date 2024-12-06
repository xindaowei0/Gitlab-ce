# frozen_string_literal: true

module WorkItems
  module DataSync
    module NonWidgets
      class RelatedVulnerabilities < ::WorkItems::DataSync::BaseCallback
        def after_save_commit
          # vulnerabilities are only linked to project level work items
          return if target_work_item.project.nil?
          return if target_work_item.project.nil?

          work_item.vulnerability_links.each_batch(of: BATCH_SIZE) do |vulnerability_links_batch|
            ::Vulnerabilities::IssueLink.insert_all(new_work_item_vulnerability_links(vulnerability_links_batch))
          end
        end

        def post_move_cleanup
          # do it
        end

        private

        def new_work_item_vulnerability_links(vulnerability_links_batch)
          vulnerability_links_batch.map do |vulnerability_link|
            vulnerability_link.attributes.except("id").tap do |attrs|
              attrs["issue_id"] = target_work_item.id
              # Replicating current behaviour, but we need to clarify what to do with project_id in this case:
              # - Do we set the project_id to new work item or do we set it to vulnerability project_id?
              # - Do we need to copy the `vulnerability` record into new destination as well?
              # attrs["project_id"] = target_work_item.project_id
            end
          end
        end
      end
    end
  end
end
