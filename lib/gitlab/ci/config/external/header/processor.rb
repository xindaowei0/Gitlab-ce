# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module External
        module Header
          ##
          # Header include processor
          #
          # Processes header includes to merge input definitions.
          # Inherits from External::Processor and overrides only the Mapper instantiation.
          class Processor < ::Gitlab::Ci::Config::External::Processor
            private

            def mapper
              Header::Mapper.new(@values, @context)
            end

            def merge_external_files!
              @external_files.each do |file|
                logger.instrument(:config_external_merge) do
                  validate_no_duplicate_inputs!(file.to_hash[:inputs], file.location)
                  @content.deep_merge!(file.to_hash)
                end
              end
            end

            def append_inline_content!
              validate_no_duplicate_inputs!(@values[:inputs], 'inline spec')
              @content.deep_merge!(@values)
            end

            def validate_no_duplicate_inputs!(new_inputs, source_description)
              return unless new_inputs

              new_input_keys = new_inputs.keys
              existing_input_keys = @content[:inputs]&.keys || []

              duplicate_keys = new_input_keys & existing_input_keys

              return unless duplicate_keys.any?

              raise DuplicateInputError,
                "Duplicate input keys found in '#{source_description}': #{duplicate_keys.join(', ')}. " \
                  "Input keys must be unique across all included files and inline specifications."
            end
          end
        end
      end
    end
  end
end
