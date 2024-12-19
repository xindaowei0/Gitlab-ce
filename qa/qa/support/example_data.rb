# frozen_string_literal: true

module QA
  module Support
    # Helper class to get example data based on particular run configuration
    # This is helpful when determining which examples would be executed in a particular run
    #
    class ExampleData
      class << self
        # Fetch example data for particular tag and spec combination
        #
        # @param tags [Array<String>]
        # @param specs [Array<String>]
        # @param logger [Logger]
        # @return [Array<Hash>]
        def fetch(tags, specs = nil, logger: Runtime::Logger.logger)
          logger.debug("Fetching example data for tags '#{tags}'")

          Tempfile.open("test-metadata.json") do |file|
            tags = tags.presence || Specs::Runner::DEFAULT_SKIPPED_TAGS.map { |tag| "~#{tag}" }
            args = [
              "--dry-run",
              "--format", QA::Support::JsonFormatter.to_s, "--out", file.path,
              *tags.flat_map { |tag| ["--tag", tag.to_s] }
            ]
            specs.blank? ? args.push(*Specs::Runner::DEFAULT_TEST_PATH_ARGS) : args.push("--", *specs)

            logger.debug("Executing rspec in subprocess with args: #{args.join(' ')}")
            status = run_rspec_subprocess(args)
            unless status.success?
              logger.error("Failed to fetch example data for tags '#{tags}'")
              raise "Failed to fetch example data for tags '#{tags}'"
            end

            JSON.load_file(file, symbolize_names: true)[:examples]
          end
        end

        private

        # Execute rspec in a forked subprocess with dry run enabled
        #
        # @param args [Array<String>]
        # @return [Process::Status]
        def run_rspec_subprocess(args)
          Process.fork do
            ENV.store("QA_RSPEC_DRY_RUN", "true")

            status = RSpec::Core::Runner.run(args)
            Kernel.exit(status)
          end
          _pid, status = Process.wait2

          status
        end
      end
    end
  end
end
