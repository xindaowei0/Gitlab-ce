# frozen_string_literal: true

module Gitlab
  module WorkItems
    class TimeTrackingExtractor
      # Matches @1d3h15m format (no spaces between time units)
      TIME_TRACKING_REGEX = /@(\d+d)?(\d+h)?(\d+m)?(\d+s)?/

      def initialize(project, current_user = nil)
        @project = project
        @current_user = current_user
        @extractor = Gitlab::ReferenceExtractor.new(project, current_user)
      end

      def extract_time_spent(message)
        return {} if message.nil?

        time_spent_matches = {}

        # Extract time tracking information
        message.scan(TIME_TRACKING_REGEX) do |_match|
          time_string = Regexp.last_match[0].delete('@')
          time_spent = Gitlab::TimeTrackingFormatter.parse(time_string)

          next unless time_spent

          # Extract referenced issues from the same message
          @extractor.analyze(message)
          issues = (@extractor.issues + @extractor.work_items).uniq(&:id)

          # Associate time spent with each referenced issue
          issues.each do |issue|
            next if @project.forked_from?(issue.project)

            time_spent_matches[issue] = time_spent
          end
        end

        time_spent_matches
      end
    end
  end
end
