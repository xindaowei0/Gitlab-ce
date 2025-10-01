# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module External
        module Header
          module File
            ##
            # Header include remote file processing
            #
            # Inherits remote file fetching logic from External::File::Remote
            # including HTTP requests, error handling, and integrity verification.
            # Specializes in extracting inputs only for header processing.
            class Remote < ::Gitlab::Ci::Config::External::File::Remote
              include Gitlab::Utils::StrongMemoize

              # Header files only extract inputs, not full config
              def inputs_hash
                return {} unless expanded_content_hash&.[](:inputs).present?

                expanded_content_hash[:inputs]
              end

              def validate_content_keys!(allowed_keys)
                return unless expanded_content_hash

                unknown_keys = expanded_content_hash.keys - allowed_keys

                return unless unknown_keys.any?

                errors.push("Header include file `#{masked_location}` contains unknown keys: #{unknown_keys}")
              end

              # Override to return inputs hash instead of full config
              def to_hash
                inputs_hash
              end

              def valid?
                errors.none?
              end

              private

              # Override to prevent recursive include expansion for headers
              def expand_includes(hash)
                hash
              end

              # For header files, we need simpler content processing
              def expanded_content_hash
                return if content_result.content.blank?

                # Don't expand includes for header files - just return the content
                content_result.content
              end
              strong_memoize_attr :expanded_content_hash
            end
          end
        end
      end
    end
  end
end
