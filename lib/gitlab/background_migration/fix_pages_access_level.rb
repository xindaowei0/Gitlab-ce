# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # corrects stored pages access level on db depending on project visibility
    class FixPagesAccessLevel
      # Project
      class Project < ActiveRecord::Base
        self.table_name = 'projects'

        PRIVATE = 0
        PUBLIC = 20
      end

      # ProjectFeature
      class ProjectFeature < ActiveRecord::Base
        include ::EachBatch

        self.table_name = 'project_features'

        belongs_to :project

        PRIVATE = 10
        ENABLED = 20
        PUBLIC  = 30
      end

      def perform(start_id, stop_id)
        ProjectFeature.where(id: start_id..stop_id).joins(:project)
            .where(pages_access_level: ProjectFeature::PUBLIC)
            .where(projects: { visibility_level: Project::PUBLIC })
            .update_all(pages_access_level: ProjectFeature::ENABLED)

        access_control_is_enabled = Gitlab.config.pages.access_control

        ProjectFeature.where(id: start_id..stop_id).joins(:project)
            .where(pages_access_level: ProjectFeature::ENABLED)
            .where(projects: { visibility_level: Project::PRIVATE }).find_each do |project_feature|
              if access_control_is_enabled
                project_feature.update!(pages_access_level: ProjectFeature::PRIVATE)
              else
                fixed_access_level = project_feature.project.pages_deployed? ? ProjectFeature::PUBLIC : ProjectFeature::PRIVATE
                project_feature.update!(pages_access_level: fixed_access_level)
              end
            end
      end
    end
  end
end
