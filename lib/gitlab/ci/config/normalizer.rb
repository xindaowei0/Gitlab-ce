# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      class Normalizer
        include Gitlab::Utils::StrongMemoize

        def initialize(jobs_config)
          @jobs_config = jobs_config
        end

        def normalize_jobs
          return @jobs_config if parallelized_jobs.empty?

          parallelized_config = expand_parallelize_jobs

          parallelized_config.each do |job_name, config|
            config[:dependencies] = expand_names(config[:dependencies])
            config[:needs] = expand_names(config[:needs])
          end
        end

        private

        def parallelized_jobs
          strong_memoize(:parallelized_jobs) do
            @jobs_config.each_with_object({}) do |(job_name, config), hash|
              next unless config[:parallel]

              hash[job_name] = self.class.parallelize_job_names(job_name, config[:parallel])
            end
          end
        end

        def expand_parallelize_jobs
          strong_memoize(:expand_parallelize_jobs) do
            @jobs_config.each_with_object({}) do |(job_name, config), hash|
              if parallelized_jobs.key?(job_name)
                parallelized_jobs[job_name].each_with_index do |name, index|
                  hash[name.to_sym] = config.merge(name: name, instance: index + 1)
                end
              else
                hash[job_name] = config
              end
            end
          end
        end

        def expand_names(job_names)
          return unless job_names

          job_names.map do |job_name|
            if all_jobs = parallelized_jobs[job_name]
              all_jobs
            else
              job_name
            end
          end.flatten
        end

        def self.parallelize_job_names(name, total)
          Array.new(total) { |index| "#{name} #{index + 1}/#{total}" }
        end
      end
    end
  end
end
