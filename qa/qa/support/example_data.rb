# frozen_string_literal: true

module QA
  module Support
    # Helper class to get example data based on particular run configuration
    # This is helpful when determining which examples would be executed in a particular run
    #
    class ExampleData
      # Fetch example data for particular tag and spec combination
      #
      # @param tags [Array<String>]
      # @param specs [Array<String>]
      # @return [Array<Hash>]
      def self.fetch(tags, specs = nil)
        Tempfile.open("test-metadata.json") do |file|
          tags = tags.presence || Specs::Runner::DEFAULT_SKIPPED_TAGS.map { |tag| "~#{tag}" }
          Runtime::Logger.debug("Fetching example data for tags '#{tags}'")
          Process.fork do
            err = StringIO.new
            args = ["--dry-run", *tags.flat_map { |tag| ["--tag", tag.to_s] }]
            specs.blank? ? args.push(*Specs::Runner::DEFAULT_TEST_PATH_ARGS) : args.push("--", *specs)

            # Clear variables that automatically add formatters in spec_helper
            %w[CI CI_SERVER COVERBAND_ENABLED].each { |var| ENV.delete(var) }
            RSpec.configure { |config| config.add_formatter(Support::JsonFormatter, file.path) }

            status = RSpec::Core::Runner.run(args, err, StringIO.new)
            Runtime::Logger.error("Subprocess failed! Err output: #{err.string}") if status.nonzero?
            Kernel.exit(status)
          end
          _pid, status = Process.wait2
          raise "Failed to fetch example data for tags #{tags}" unless status.success?

          JSON.load_file(file, symbolize_names: true)[:examples]
        end
      end
    end
  end
end
