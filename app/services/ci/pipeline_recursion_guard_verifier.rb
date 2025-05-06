# frozen_string_literal: true

module Ci
  # PipelineRecursionGuardVerifier is responsible for validating pipeline chains in GitLab CI/CD.
  #
  # This service class prevents infinite recursion when builds trigger new pipelines
  # using CI_JOB_TOKEN to push changes. It uses Redis to:
  #
  # 1. Track the depth of pipeline chains created through CI_JOB_TOKEN
  # 2. Enforce a maximum chain depth (5 levels) to prevent infinite recursion
  # 3. Allow legitimate multi-stage pipeline workflows to function properly
  #
  #
  # @example
  #   verifier = Ci::PipelineRecursionGuardVerifier.new(params)
  #   result = verifier.execute
  #   if result.success?
  #     # Pipeline chain is valid and was created successfully
  #   else
  #     # Chain verification failed, likely due to exceeding depth limit
  #   end
  class PipelineRecursionGuardVerifier
    include Gitlab::Utils::StrongMemoize

    # Maximum allowed depth for pipeline chains
    MAX_CHAIN_DEPTH = 5

    # Redis key expiration time (1 week)
    # This covers the typical lifetime of CI/CD pipelines while preventing key accumulation
    KEY_EXPIRY = 1.week.to_i

    # Redis key prefix for pipeline chains
    KEY_PREFIX = 'pipeline_recursion_guard'

    def initialize(params)
      @params = params
    end

    def execute
      return ServiceResponse.error(message: 'No Build ID provided') unless build_id.present?
      return ServiceResponse.error(message: 'Build ID not found') unless current_build

      # Skip verification for scheduled pipelines (they are exempt from recursion checks)
      return ServiceResponse.success if current_build.pipeline.source == 'schedule'

      # Process each git change (new commit)
      changes_list.changes.each do |change|
        new_rev, old_rev = change.values_at(:newrev, :oldrev)

        previous_depth = get_chain_depth(old_rev)

        new_depth = previous_depth + 1

        if new_depth >= MAX_CHAIN_DEPTH
          return ServiceResponse.error(
            message: "Pipeline chain depth exceeds maximum allowed (#{MAX_CHAIN_DEPTH})"
          )
        end

        record_chain_depth(new_rev, new_depth)
      end

      ServiceResponse.success
    rescue Redis::BaseError => e
      ServiceResponse.error(message: "Redis error: #{e.message}")
    end

    private

    attr_reader :params

    def build_id
      @build_id ||= params.dig("gitaly_context", "glBuildId")
    end

    def changes_list
      @changes_list ||= Gitlab::ChangesList.new(params['changes'])
    end

    def current_build
      @current_build ||= ::Ci::Build.find_by_id(build_id)
    end

    def redis_key(sha)
      "#{KEY_PREFIX}:{#{sha}}"
    end

    def get_chain_depth(sha)
      depth = redis.get(redis_key(sha))
      return 0 if depth.blank?

      depth.to_i
    end

    def record_chain_depth(sha, depth)
      redis.set(redis_key(sha), depth.to_s, ex: KEY_EXPIRY)
    end

    def redis
      Gitlab::Redis::SharedState.with { |redis_connection| redis_connection }
    end
    strong_memoize_attr :redis
  end
end
