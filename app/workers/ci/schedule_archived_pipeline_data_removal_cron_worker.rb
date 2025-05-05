# frozen_string_literal: true

module Ci
  class ScheduleArchivedPipelineDataRemovalCronWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- does not perform work scoped to a context

    idempotent!
    deduplicate :until_executed, including_scheduled: true
    feature_category :continuous_integration
    sidekiq_options retry: 3
    data_consistency :delayed

    defer_on_database_health_signal :gitlab_ci, [:p_ci_pipelines, :p_ci_builds, :p_ci_builds_metadata], 10.minutes

    def perform
      # We could use a configurable limit here, but with the #additional_offset
      # options here it might not be necessary. This worker only adds to the Redis
      # queue, and we can control the length of the queue using the offset.

      archived_pipelines_relation.each_batch(order: :desc) do |pipe_batch|
        pipe_batch.each do |pipe|
          next unless Feature.enabled?(:clear_data_from_archived_pipelines, pipe.project)

          enqueue_for_data_removal(pipe) if metadata_to_clear?(pipe)
        end
      end

      # Ci::ArchivedPipelineDataRemovalWorker.perform_with_capacity
    end

    private

    def archived_pipelines_relation
      # Target Index: p_ci_pipelines_project_id_status_created_at_idx
      #   ON ONLY p_ci_pipelines
      #   USING btree (project_id, status, created_at);

      Ci::Pipeline.for_status(Ci::Pipeline::COMPLETED_STATUSES).created_before(archival_cutoff)
    end

    def archival_cutoff
      Gitlab::CurrentSettings.current_application_settings.archive_builds_older_than - additional_offset
    end

    def additional_offset
      # Add some feature-flagged options here
      # return 10.years if ten_year_offset?
      # return  5.years if five_year_offset?

      5.minutes
    end

    def metadata_to_clear?(pipe)
      pipe.processables.with_clearable_data_on_archive.any?
    end

    def enqueue_for_data_removal(pipe)
      Gitlab::Redis::SharedState.with do |redis|
        redis.pipelined do |pipeline|
          # pipeline here is the Redis connection
          # pipe is a Ci::Pipeline

          pipeline.rpush(queue_key, pipe.id)
        end
      end
    end

    def queue_key
      Ci::ArchivedPipelineDataRemovalWorker::QUEUE_KEY
    end
  end
end
