# frozen_string_literal: true

module InternalEventsCli
  module Flows
    class DatabaseMetricDefiner
      include Helpers
      include Text::MetricDefiner

      SCHEMA = ::JSONSchemer.schema(Pathname('config/metrics/schema/base.json'))
      # TODO: implement more steps https://gitlab.com/gitlab-org/gitlab/-/issues/464066
      STEPS = [
        'New Metric',
        'Group',
        'Save files'
      ].freeze

      attr_reader :cli

      def initialize(cli)
        @cli = cli
        @metric = DatabaseMetric.new
      end

      def run
        unless ActiveModel::Type::Boolean.new.cast(ENV['ENABLE_DATABASE_METRIC'])
          cli.error DATABASE_METRIC_NOTICE
          cli.say feedback_notice
          return
        end

        prompt_for_product_group

        # TODO: replace hardcoded assignments with prompts https://gitlab.com/gitlab-org/gitlab/-/issues/464066
        metric.description = 'Count of issues'
        metric.time_frame = %w[7d 28d]
        metric.tiers = %w[premium ultimate]
        metric.key_path = 'issues_count'
        metric.instrumentation_class = 'CountIssuesMetric'
        metric.product_categories = ['global_search']
        metric.milestone = MILESTONE

        outcome = create_metric_file
        prompt_for_next_steps(outcome)
      end

      private

      attr_reader :metric

      def prompt_for_product_group
        new_page!(on_step: 'Group', steps: STEPS)

        metric.product_group = prompt_for_group_ownership('Which group owns the metric?')
      end

      def create_metric_file
        new_page!(on_step: 'Save files', steps: STEPS)

        cli.say show_all_metric_paths(metric)
        cli.say "\n"

        cli.say format_prompt(format_subheader('SAVING FILE', metric.description))
        cli.say "\n"

        prompt_to_save_file(metric.file_path, metric.formatted_output)
      end

      def show_all_metric_paths(metric)
        time_frames = metric.time_frame.value

        return unless time_frames.is_a?(Array) && time_frames.length > 1

        cli.say <<~TEXT
          #{format_info "This would create #{time_frames.length} metrics with the following key paths:"}

          #{time_frames.map do |time_frame|
            "#{TimeFramedKeyPath::METRIC_TIME_FRAME_DESC[time_frame]}: #{format_info(TimeFramedKeyPath.build(metric.key_path, time_frame))}" # {' '}
          end.join("\n")}
        TEXT
      end

      def file_saved_context_message(attributes)
        format_prefix "  ", <<~TEXT.chomp
          - Visit #{format_info('https://metrics.gitlab.com')} to find dashboard links for this metric
          #{metric_dashboard_links(attributes)}
        TEXT
      end

      def metric_dashboard_links(attributes)
        time_frames = attributes['time_frame']

        unless time_frames.is_a?(Array)
          return "- Metric trend dashboard: #{format_info(metric_trend_path(attributes['key_path']))}"
        end

        dashboards = time_frames.map do |time_frame|
          key_path = TimeFramedKeyPath.build(attributes['key_path'], time_frame)
          "  - #{format_info(metric_trend_path(key_path))}"
        end
        ["- Metric trend dashboards:", *dashboards].join("\n")
      end

      def prompt_for_next_steps(outcome = nil)
        new_page!

        outcome ||= '  No files saved.'

        cli.say <<~TEXT
          #{divider}
          #{format_info('Done with metric definitions!')}

          #{outcome}
          #{divider}

            Want to verify the metrics? Check out the group::#{metric[:product_group]} Metrics Exploration Dashboard in Tableau
              Note: The Metrics Exploration Dashboard data would be available ~1 week after deploy for Gitlab.com, ~1 week after next release for self-managed
              Link: #{format_info(metric_exploration_group_path(metric[:product_group], find_stage(metric.product_group)))}

            Typical flow: Define metric > Merge/Deploy MR > Verify data in Tableau/Snowflake

        TEXT

        next_step = cli.select("How would you like to proceed?", **select_opts) do |menu|
          menu.enum "."

          menu.choice "New Event -- define a new event", :new_event
          menu.choice "New Metric -- define another metric", :new_metric
          menu.choice "View Usage -- look at code examples", :view_usage
          choice = 'Exit'
          menu.default choice
          menu.choice choice, :exit
        end

        case next_step
        when :new_event
          EventDefiner.new(cli).run
        when :new_metric
          MetricDefiner.new(cli).run
        when :view_usage
          UsageViewer.new(cli).run
        when :exit
          cli.say feedback_notice
        end
      end
    end
  end
end
