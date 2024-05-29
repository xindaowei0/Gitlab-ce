# frozen_string_literal: true

module Integrations
  module Exclusions
    class CreateService < BaseService
      def execute
        super do
          project_integrations = create_project_integrations
          group_integrations = create_group_integrations
          ServiceResponse.success(payload: group_integrations + project_integrations)
        end
      end

      private

      def create_project_integrations
        projects = filter_with_existing_ancestor_integrations(filtered_projects)
        return [] unless projects.present?

        integration_attrs = projects.map do |project|
          {
            project_id: project.id,
            type_new: integration_type,
            active: false,
            inherit_from_id: nil
          }
        end

        return Integration.none unless integration_attrs.present?

        result = Integration.upsert_all(integration_attrs, unique_by: [:project_id, :type_new])
        Integration.id_in(result.rows.flatten)
      end

      def create_group_integrations
        groups = filter_with_existing_ancestor_integrations(filtered_groups)
        return [] unless groups.present?

        existing_group_integrations = integration_model.for_group(groups)
        existing_group_ids = existing_group_integrations.map(&:group_id).to_set
        groups_missing_integrations = groups.reject do |g|
          existing_group_ids.include?(g.id)
        end

        new_group_integrations = groups_missing_integrations.map do |g|
          integration_model.create!(group: g, active: false, inherit_from_id: nil, instance: false)
        end

        existing_group_integrations.update_all(inherit_from_id: nil, active: false)
        (existing_group_integrations + new_group_integrations).each do |gi|
          PropagateIntegrationWorker.perform_async(gi.id)
        end
        existing_group_integrations
      end

      def filter_with_existing_ancestor_integrations(items)
        # Filter groups or projects for which there is an ancestor group that already provides the exclusion
        items.reject do |item|
          Integration.default_integration(integration_type, item) != instance_integration
        end
      end

      # Filter intra-execution group collisions
      def filtered_groups
        group_ids = groups.map(&:id)
        groups.reject do |g|
          if g.use_traversal_ids?
            g.traversal_ids[...-1].intersect?(group_ids)
          else
            g.ancestors.id_in(group_ids).exist?
          end
        end
      end
      strong_memoize_attr :filtered_groups

      # Filter intra-execution project-group collisions
      def filtered_projects
        filtered_group_ids = filtered_groups.map(&:id)

        projects.reject do |p|
          if p.namespace.use_traversal_ids?
            p.namespace.traversal_ids.intersect?(filtered_group_ids)
          else
            p.ancestors.id_in(filtered_group_ids).exist?
          end
        end
      end
      strong_memoize_attr :filtered_projects
    end
  end
end
