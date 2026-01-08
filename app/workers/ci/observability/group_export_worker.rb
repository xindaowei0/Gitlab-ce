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
        groups_to_process = gather_groups_to_process(group)

        groups_to_process.each do |subgroup|
          process_direct_projects(subgroup)
        end
      end

      def gather_groups_to_process(group)
        descendants = group.descendants.to_a
        return [] if descendants.empty?

        descendants_by_id = descendants.index_by(&:id)
        descendant_ids = descendants.map(&:id)

        groups_with_settings = ::Observability::GroupO11ySetting
          .search_by_group_id(descendant_ids)
          .pluck_group_ids

        excluded_group_ids = Set.new
        groups_with_settings.each do |group_id|
          excluded_group = descendants_by_id[group_id]

          descendant_ids = excluded_group.self_and_descendant_ids.map(&:id)
          excluded_group_ids.merge(descendant_ids)
        end

        descendants.delete_if { |subgroup| excluded_group_ids.include?(subgroup.id) }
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
