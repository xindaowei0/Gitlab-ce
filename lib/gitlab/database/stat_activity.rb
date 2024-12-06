# frozen_string_literal: true

module Gitlab
  module Database
    class StatActivity
      # Keep 5 minutes worth of samples
      SAMPLING_WINDOW_SECONDS = 60 * 5
      PREDOMINANT_MIN_SAMPLES = 4

      attr_reader :connection_name

      class << self
        def write(connection_name, sample)
          new(connection_name).write(sample)
        end
      end

      def initialize(connection_name)
        @connection_name = connection_name
      end

      def write(sample)
        aggregate_sample_data(sample).each do |application, database, payload|
          update_cached_samples(application, database, payload)
        end
      end

      # Get predominant workers for each
      # db_config_database (gitlabhq_production_sidekiq/gitlabhq_production_sidekiq_urgent).
      # Returns { gitlabhq_production_sidekiq -> WorkerA, gitlabhq_production_sidekiq_urgent -> WorkerB }
      def get_predominant_workers
        {}.tap do |res|
          samples_by_db_config_database.each do |db_config_database, samples|
            parsed_samples = Gitlab::Json.parse(samples)

            next if parsed_samples.length < PREDOMINANT_MIN_SAMPLES

            highest_workers = parsed_samples.last(PREDOMINANT_MIN_SAMPLES).map do |sample|
              non_idle_by_worker(sample).max_by { |_worker, count| count }.first
            end

            res[db_config_database] = highest_workers.uniq.first if highest_workers.uniq.length == 1
          end
        end
      end

      private

      def hash_key(application)
        "gitlab:pg_stat_sampler:#{connection_name}:#{application}:samples"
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

      def aggregate_sample_data(data)
        data
          .filter { |d| d['application'] && d['endpoint'] && d['database'] && d['state'] }
          .group_by { |c| [c['application'], c['database']] }
          .map do |group_on, inner|
            application = group_on[0]
            db_config_database = group_on[1]

            # get a map of { endpoints -> { state -> count } }
            payload = inner
              .group_by { |c| c['endpoint'] }
              .transform_values do |value|
              value.to_h { |tup| [tup['state'], tup['count']] }
            end

            [application, db_config_database, payload]
          end
      end

      def samples_by_db_config_database
        with_redis { |c| c.hgetall(hash_key(Gitlab.process_name)) }
      end

      def non_idle_by_worker(sample)
        sample["payload"].transform_values do |states|
          states.reject { |state, _count| state == "idle" }.values.sum
        end
      end

      def with_redis(&)
        Gitlab::Redis::SharedState.with(&)
      end
    end
  end
end
