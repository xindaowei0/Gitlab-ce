# frozen_string_literal: true

module Database # rubocop:disable Gitlab/BoundedContexts -- Database Framework
  class CollationCheckerWorker
    include ApplicationWorker

    COLLATION_CHECK_CACHE_TTL = 1.week.to_i
    COLLATION_CHECK_CACHE_KEY = 'gitlab:database:collation_check:latest'

    feature_category :database
    sidekiq_options retry: false
    data_consistency :sticky
    deduplicate :until_executing
    idempotent!

    def perform
      result = Gitlab::Database::CollationChecker.run(database_name: 'main')

      result_with_metadata = {
        'metadata' => {
          'last_run_at' => Time.current.iso8601
        },
        'databases' => result
      }

      Gitlab::Redis::SharedState.with do |redis|
        redis.set(
          COLLATION_CHECK_CACHE_KEY,
          result_with_metadata.to_json,
          ex: COLLATION_CHECK_CACHE_TTL
        )
      end
    rescue StandardError => e
      Gitlab::AppLogger.error("CollationCheckerWorker failed: #{e.message}")
      raise
    end
  end
end
