# frozen_string_literal: true

module Gitlab
  module Database
    class StatActivitySampler
      # Lookup the pg_stat_get_activity(-1) function instead of pg_stat_activity table.
      # This query returns non-null `query` only for users which the connection is authorised to.
      # Minimally, the rails application is able to
      PG_STAT_ACTIVITY_SAMPLER_SQL = <<~SQL
        SELECT
          a.matches[1] AS application,
          a.matches[2] AS endpoint,
          a.matches[3] AS database,
          COUNT(*) active_count
        FROM (
          SELECT
            regexp_matches(query, '^\\s*(?:\\/\\*(?:application:(\\w+),?)?(?:correlation_id:\\w+,?)?(?:jid:\\w+,?)?(?:endpoint_id:([\\w/\\-\\.:\\\#\\s]+),?)?(?:db_config_database:(\\w+),?)?.*?\\*\\/)?\\s*(\\w+)') AS matches
          FROM
            pg_stat_get_activity(-1)
          ) a
        GROUP BY application, endpoint, database
        ORDER BY active_count DESC
      SQL

      # Keep 5 minutes worth of samples
      SAMPLING_WINDOW_SECONDS = 60 * 5
      SAMPLING_INTERVAL = 15

      attr_reader :connection

      def initialize(connection)
        @connection = connection
      end

      def execute
        has_lock = with_redis { |c| c.set(lock_key, 1, nx: true, ex: SAMPLING_INTERVAL) }
        return unless has_lock

        sample = sample_pg_stat_activity
        tally_group_by_app_and_db = process_sample_data(sample)

        tally_group_by_app_and_db.each do |application, database, payload|
          update_cached_samples(application, database, payload)
        end
      end

      def read_cached(application)
        h = c.hgetall(hash_key(application))
        h.delete['updated_at']

        h.transform_values do |v|
          ::Gitlab::Json.parse(v)
        end
      end

      private

      def lock_key
        "gitlab:pg_stat_sampler:#{@connection.load_balancer.name}:lock"
      end

      def hash_key(application)
        "gitlab:pg_stat_sampler:#{@connection.load_balancer.name}:#{application}:samples"
      end

      def update_cached_samples(application, database, payload)
        cached_samples = with_redis do |c|
          c.hget(hash_key(application), database)
        end

        now = Time.now.utc.to_i
        sample = {
          'created_at' => now,
          'payload' => payload
        }

        existing_samples = cached_samples ? ::Gitlab::Json.parse(cached_samples) : []
        existing_samples.append(sample)

        existing_samples = existing_samples.filter { |s| s['created_at'] > now - SAMPLING_WINDOW_SECONDS }

        with_redis do |c|
          c.hset(hash_key(application), database, ::Gitlab::Json.dump(existing_samples))
        end
      end

      def sample_pg_stat_activity
        Gitlab::Database::LoadBalancing::Session.current.use_primary do
          connection.execute(PG_STAT_ACTIVITY_SAMPLER_SQL).to_a
        end
      end

      def process_sample_data(data)
        data
          .filter { |d| d['application'] && d['endpoint'] && d['database'] }
          .group_by { |c| [c['application'], c['database']] }
          .map do |group_on, data|
            application = group_on[0]
            db_config_database = group_on[1]

            payload = data.to_h { |tup| [tup['endpoint'], tup['active_count']] }

            [application, db_config_database, payload]
          end
      end

      def with_redis(&)
        Gitlab::Redis::SharedState.with(&)
      end
    end
  end
end
