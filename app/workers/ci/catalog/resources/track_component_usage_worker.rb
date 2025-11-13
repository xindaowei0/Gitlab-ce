# frozen_string_literal: true

module Ci
  module Catalog
    module Resources
      class TrackComponentUsageWorker
        include ApplicationWorker
        include PipelineQueue

        data_consistency :sticky
        feature_category :pipeline_composition
        urgency :low
        defer_on_database_health_signal :gitlab_main
        idempotent!

        def perform(component_hash, project_id, user_id)
          project = Project.find_by_id(project_id)
          return unless project

          user = User.find_by_id(user_id)

          component_project = Project.find_by_id(component_hash['project_id'])
          return unless component_project

          component = ::Ci::Catalog::ComponentsProject.new(component_project, component_hash['sha'])
            .find_catalog_component(component_hash['name'])
          return unless component

          track_event(component, project, user)
        end

        private

        def track_event(component, project, user)
          Gitlab::InternalEvents.track_event(
            'ci_catalog_component_included',
            namespace: project.namespace,
            project: project,
            user: user,
            additional_properties: {
              label: "#{component.project.full_path}/#{component.name}",
              value: component.component_type_before_type_cast,
              property: component.version.name
            }
          )

          ::Ci::Components::Usages::CreateService.new(component, used_by_project: project).execute
        end
      end
    end
  end
end
