# frozen_string_literal: true

module QA
  module Support
    module Formatters
      class Configuration
        class << self
          def add_rspec_formatters!(config)
            config.add_formatter ContextFormatter
            config.add_formatter QuarantineFormatter
            config.add_formatter FeatureFlagFormatter
            config.add_formatter TestMetricsFormatter if Runtime::Env.running_in_ci?
            config.add_formatter CoverbandFormatter if Runtime::Env.coverband_enabled?
            return unless Runtime::Env.save_test_json_report?

            # TODO: move JsonFormatter to Formatter namespace
            config.add_formatter Support::JsonFormatter, output_file_path("rspec", "json")
          end

          private

          def output_file_path(prefix, extension)
            path = ["tmp/#{prefix}-#{ENV['CI_JOB_NAME_SLUG'] || 'local'}"]
            path << "-#{ENV['TEST_ENV_NUMBER'] || 1}" if Runtime::Env.parallel_run?
            path << ".#{extension}"

            path.join
          end
        end
      end
    end
  end
end
