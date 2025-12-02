# frozen_string_literal: true

module Ci
  module Observability
    class GroupExportWorker
      include ApplicationWorker

      deduplicate :until_executed
      queue_namespace :pipeline_hooks
      worker_resource_boundary :cpu
      data_consistency :delayed
      sidekiq_options retry: 3
      sidekiq_options dead: false
      feature_category :observability
      urgency :low

      idempotent!

      defer_on_database_health_signal :gitlab_main

      DAYS_AGO = 10

      def perform(group_id, days_ago = DAYS_AGO)
        raise ArgumentError, 'days_ago must be a positive number' unless days_ago.is_a?(Numeric) && days_ago > 0

        @days_ago = days_ago.to_i.days.ago
        group = ::Group.find_by_id(group_id)
        return unless group

        process_direct_projects(group)

        process_subgroups(group)
      end

      private

      attr_reader :days_ago

      def process_direct_projects(group)
        group.projects.find_each do |project|
          enqueue_pipelines_for_project(project)
        end
      end

      def process_subgroups(group)
        descendants = group.descendants.with_observability_group_o11y_setting.to_a
        descendants.each do |subgroup|
          if subgroup.observability_group_o11y_setting.present?
            subgroup.descendants.each do |subsubgroup|
              descendants.delete(subsubgroup)
            end
            next
          end

          process_direct_projects(subgroup)
        end
      end

      def enqueue_pipelines_for_project(project)
        completed_pipelines = project.all_pipelines
          .for_status(Ci::Pipeline.completed_statuses)
          .created_on_or_after(days_ago)

        completed_pipelines.find_each do |pipeline|
          Ci::Observability::ExportWorker.perform_async(pipeline.id)
        end
      end
    end
  end
end
