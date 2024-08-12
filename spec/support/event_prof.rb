# frozen_string_literal: true

return unless ENV['EVENT_PROF']
return unless ENV['EVENT_PROF_FORMAT'] == 'json'

require 'json'

module Support
  module EventProf
    module JsonPrinter
      def print
        super

        # group_location => {
        #   event => result
        # }
        json = Hash.new { |hash, location| hash[location] = {} }

        @profiler.each do |profile|
          collect_data(json, profile)
        end

        write_json(json)
      end

      private

      def collect_data(json, profile)
        profile.results[:groups].each do |group|
          metadata = group[:id].metadata
          path = metadata[:file_path]
          json[path][:description] = metadata[:description]
          json[path][:type] = metadata[:type] || '?'
          json[path][:examples] = group[:id].descendant_filtered_examples.size

          json[path][profile.event] = {
            time: group[:time],
            run_time: group[:run_time],
            count: group[:count]
          }
        end
      end

      def write_json(json)
        filename = ENV['EVENT_PROF_JSON_FILE'] || 'event_prof'
        filename = filename.gsub(/\W/, '_')
        filename = "#{filename}.json"

        path = TestProf.artifact_path(filename)

        File.write(path, JSON.generate(json)) # rubocop:disable Gitlab/Json -- This is fine.

        log :info, "EventProf results written to #{path}"
      end
    end
  end
end

TestProf::EventProf::RSpecListener.prepend Support::EventProf::JsonPrinter
