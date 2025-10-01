# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module External
        module Header
          ##
          # Header include processor
          #
          # Processes header includes to extract and merge input definitions.
          # Unlike regular includes, this only merges inputs, not full config.
          # Follows the same pattern as External::Processor for consistency.
          class Processor
            IncludeError = Class.new(StandardError)

            attr_reader :context, :logger

            def initialize(values, context)
              @values = values
              @context = context
              @logger = context.logger
              @external_files = []
              @merged_inputs = {}
            end

            # Main interface - processes includes and returns processed spec
            def perform
              return @values unless has_includes?

              logger.instrument(:config_header_processor) do
                load_external_files!
                validate_external_files!
                merge_external_inputs!
                merge_inline_inputs!
                build_processed_spec
              end
            rescue Header::Mapper::Error, External::Mapper::AmbigiousSpecificationError, OpenSSL::SSL::SSLError => e
              raise IncludeError, e.message
            end

            # Check if processing is needed
            def has_includes?
              @values[:include].present?
            end

            private

            def load_external_files!
              @external_files = Header::Mapper.new(@values, context).process
            end

            def validate_external_files!
              @external_files.each do |file|
                raise IncludeError, file.error_message unless file.valid?
              end
            end

            def merge_external_inputs!
              @external_files.each do |file|
                logger.instrument(:config_header_external_merge) do
                  @merged_inputs.deep_merge!(file.to_hash)
                end
              end
            end

            def merge_inline_inputs!
              # Inline inputs take precedence over external ones
              @merged_inputs.deep_merge!(@values[:inputs]) if @values[:inputs].present?
            end

            def build_processed_spec
              result = @values.dup
              result.delete(:include)
              result[:inputs] = @merged_inputs if @merged_inputs.present?
              result
            end
          end
        end
      end
    end
  end
end
