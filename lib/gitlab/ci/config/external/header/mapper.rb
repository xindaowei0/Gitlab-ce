# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module External
        module Header
          ##
          # Header include mapper
          #
          # Maps header include configurations to appropriate file handler classes.
          # Currently supports only local files for header includes.
          class Mapper
            include Gitlab::Utils::StrongMemoize

            Error = Class.new(StandardError)
            AmbigiousSpecificationError = Class.new(Error)
            InvalidTypeError = Class.new(Error)

            def initialize(values, context)
              @locations = Array.wrap(values.fetch(:include, [])).compact
              @context = context
            end

            def process
              return [] if @locations.empty?

              context.logger.instrument(:config_header_mapper_process) do
                process_without_instrumentation
              end
            end

            private

            attr_reader :context

            delegate :logger, to: :context

            def process_without_instrumentation
              # Convert string locations to hash format for consistency
              normalized_locations = @locations.map do |location|
                location.is_a?(String) ? { local: location } : location
              end

              # Use the header-specific matcher to create file objects
              files = Header::Mapper::Matcher.new(context).process(normalized_locations)

              # Validate files by calling their validation methods directly
              files.each do |file|
                file.validate_location!
                file.validate_context!
                file.validate_content!
                validate_file_keys!(file) if file.valid?
              end

              files
            end

            def validate_file_keys!(file)
              # Header includes have more restricted allowed keys
              allowed_keys = %i[inputs]
              file.validate_content_keys!(allowed_keys) if file.respond_to?(:validate_content_keys!)
            end
          end
        end
      end
    end
  end
end
