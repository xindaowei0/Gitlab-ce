# frozen_string_literal: true

return unless ENV['FPROF'] == 'json'

require 'json'

module Support
  module FactoryProfPrinter
    class << self
      include TestProf::Logging

      def dump(result, start_time:) # rubocop:disable Lint/UnusedMethodArgument -- really unused.
        json = convert_stats(result)
        write_json(json)
      end

      private

      def convert_stats(result)
        { job_name => result.stats }
      end

      def write_json(json)
        filename = "factory_prof_#{job_name}"
        filename = filename.gsub(/\W/, '_')
        filename = "#{filename}.json"

        path = TestProf.artifact_path(filename)

        File.write(path, JSON.generate(json)) # rubocop:disable Gitlab/Json -- This is fine.

        log :info, "FactoryProf results written to #{path}"
      end

      def job_name
        ENV['CI_JOB_NAME'] || '__main__'
      end
    end
  end
end

TestProf::FactoryProf.configure do |config|
  config.printer = Support::FactoryProfPrinter
end
