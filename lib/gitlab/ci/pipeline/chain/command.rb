# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        Command = Struct.new(
          :source, :project, :current_user,
          :origin_ref, :checkout_sha, :after_sha, :before_sha, :source_sha, :target_sha,
          :schedule, :merge_request, :external_pull_request,
          :ignore_skip_ci, :save_incompleted,
          :seeds_block, :variables_attributes, :push_options,
          :chat_data, :allow_mirror_update, :bridge, :content, :dry_run, :linting, :logger, :pipeline_policy_context,
          # These attributes are set by Chains during processing:
          :config_content, :yaml_processor_result, :workflow_rules_result, :pipeline_seed,
          :pipeline_config, :partition_id, :inputs, :gitaly_context,
          keyword_init: true
        ) do
          include Gitlab::Utils::StrongMemoize

          def readonly?
            dry_run? || linting?
          end

          def dry_run?
            dry_run
          end

          def linting?
            linting
          end

          def branch_exists?
            if ::Feature.enabled?(:branches_and_tags_without_cache_pipelines, project)
              branch_exists_without_cache?
            else
              branch_exists_with_cache?
            end
          end

          def branch_exists_without_cache?
            strong_memoize(:is_branch_without_cache) do
              if branch_ref?
                # First check if branch exists using the faster branch_exists? method
                if project.repository.branch_exists?(ref)
                  true
                else
                  # If branch doesn't exist in cache, expire the branches cache
                  # and then check again with fresh data from Gitaly
                  project.repository.expire_branches_cache
                  result = project.repository.branch_exists?(ref)
                  log_cache_mismatch(branch_ref: true) if result

                  result
                end
              else
                false
              end
            end
          end

          def branch_exists_with_cache?
            strong_memoize(:is_branch) do
              branch_ref? && project.repository.branch_exists?(ref)
            end
          end

          def tag_exists?
            if ::Feature.enabled?(:branches_and_tags_without_cache_pipelines, project)
              tag_exists_without_cache?
            else
              tag_exists_with_cache?
            end
          end

          def tag_exists_without_cache?
            strong_memoize(:is_tag_without_cache) do
              if tag_ref?
                # First check if tag exists using the faster tag_exists? method
                if project.repository.tag_exists?(ref)
                  true
                else
                  # If tag doesn't exist in cache, expire the tags cache
                  # and then check again with fresh data from Gitaly
                  project.repository.expire_tags_cache
                  result = project.repository.tag_exists?(ref)
                  log_cache_mismatch(tag_ref: true) if result

                  result
                end
              else
                false
              end
            end
          end

          def tag_exists_with_cache?
            strong_memoize(:is_tag) do
              tag_ref? && project.repository.tag_exists?(ref)
            end
          end

          def merge_request_ref_exists?
            check_merge_request_ref
          end

          def ref
            strong_memoize(:ref) do
              Gitlab::Git.ref_name(origin_ref)
            end
          end

          def sha
            strong_memoize(:sha) do
              project.commit(origin_sha || origin_ref).try(:id)
            end
          end

          def origin_sha
            checkout_sha || after_sha
          end

          def before_sha
            self[:before_sha] || checkout_sha || Gitlab::Git::SHA1_BLANK_SHA
          end

          def protected_ref?
            strong_memoize(:protected_ref) do
              project.protected_for?(origin_ref)
            end
          end

          def ambiguous_ref?
            strong_memoize(:ambiguous_ref) do
              project.repository.ambiguous_ref?(origin_ref)
            end
          end

          def parent_pipeline
            bridge&.parent_pipeline
          end

          def parent_pipeline_partition_id
            parent_pipeline.partition_id if creates_child_pipeline?
          end

          def creates_child_pipeline?
            bridge&.triggers_child_pipeline?
          end

          def metrics
            @metrics ||= ::Gitlab::Ci::Pipeline::Metrics
          end

          def logger
            self[:logger] ||= ::Gitlab::Ci::Pipeline::Logger.new(project: project)
          end

          def observe_step_duration(step_class, duration)
            step = step_class.name.underscore.parameterize(separator: '_')
            logger.observe("pipeline_step_#{step}_duration_s", duration, once: true)

            if Feature.enabled?(:ci_pipeline_creation_step_duration_tracking, type: :ops)
              metrics.pipeline_creation_step_duration_histogram
                .observe({ step: step_class.name }, duration.seconds)
            end
          end

          def observe_creation_duration(duration)
            logger.observe(:pipeline_creation_duration_s, duration, once: true)

            metrics.pipeline_creation_duration_histogram
              .observe({ gitlab: gitlab_org_project?.to_s }, duration.seconds)
          end

          def observe_pipeline_size(pipeline)
            logger.observe(:pipeline_size_count, pipeline.total_size, once: true)

            metrics.pipeline_size_histogram
              .observe({ source: pipeline.source.to_s, plan: project.actual_plan_name }, pipeline.total_size)
          end

          def observe_jobs_count_in_alive_pipelines
            jobs_count = project.all_pipelines.jobs_count_in_alive_pipelines

            metrics.active_jobs_histogram
              .observe({ plan: project.actual_plan_name }, jobs_count)
          end

          def increment_pipeline_failure_reason_counter(reason)
            metrics.pipeline_failure_reason_counter
              .increment(reason: (reason || :unknown_failure).to_s)
          end

          private

          def log_cache_mismatch(branch_ref: false, tag_ref: false)
            Gitlab::AppJsonLogger.info(
              message: 'Branch or tag exists with cache mismatch',
              class: self.class.name,
              namespace_id: project.namespace_id,
              project_id: project.id,
              branch_ref: branch_ref,
              tag_ref: tag_ref,
              **Gitlab::ApplicationContext.current
            )
          end

          # Verifies that origin_ref is a fully qualified tag reference (refs/tags/<tag-name>)
          #
          # Fallbacks to `true` for backward compatibility reasons
          # if origin_ref is a short ref
          def tag_ref?
            return true if full_git_ref_name_unavailable?

            Gitlab::Git.tag_ref?(origin_ref).present?
          end

          # Verifies that origin_ref is a fully qualified branch reference (refs/heads/<branch-name>)
          #
          # Fallbacks to `true` for backward compatibility reasons
          # if origin_ref is a short ref
          def branch_ref?
            return true if full_git_ref_name_unavailable?

            Gitlab::Git.branch_ref?(origin_ref).present?
          end

          def full_git_ref_name_unavailable?
            ref == origin_ref
          end

          def gitlab_org_project?
            project.full_path == 'gitlab-org/gitlab'
          end

          def check_merge_request_ref
            MergeRequest.merge_request_ref?(origin_ref) && project.repository.ref_exists?(origin_ref)
          end
        end
      end
    end
  end
end

Gitlab::Ci::Pipeline::Chain::Command.prepend_mod
