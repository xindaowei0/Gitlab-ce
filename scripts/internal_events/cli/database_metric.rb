# frozen_string_literal: true

module InternalEventsCli
  DATABASE_METRIC_FIELDS = (InternalEventsCli::NEW_METRIC_FIELDS + [:instrumentation_class]).freeze

  DatabaseMetric = Struct.new(*DATABASE_METRIC_FIELDS, keyword_init: true) do
    def formatted_output
      InternalEventsCli::METRIC_DEFAULTS
        .merge(to_h.compact)
        .merge(
          data_source: 'database',
          key_path: key_path
        ).slice(*DATABASE_METRIC_FIELDS)
        .transform_keys(&:to_s)
        .to_yaml(line_width: 150)
    end

    def file_path
      File.join(
        *[
          distribution_path,
          'config',
          'metrics',
          time_frame.directory_name,
          file_name
        ].compact
      )
    end

    def distribution_path
      'ee' unless tiers.include?('free')
    end

    def time_frame
      Metric::TimeFrames.new(self[:time_frame])
    end

    def file_name
      # TODO: replace with something similar to event metric file_name https://gitlab.com/gitlab-org/gitlab/-/issues/464066
      "#{key_path}.yml"
    end
  end
end
