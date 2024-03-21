# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents a JWT definition.
        #
        class IdToken < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Configurable
          include ::Gitlab::Config::Entry::Attributable
          include ::Gitlab::Config::Entry::Validatable

          ALLOWED_KEYS = %i[aud file].freeze

          attributes ALLOWED_KEYS

          entry :file, ::Gitlab::Config::Entry::Boolean,
            description: 'Should the created variable be of file type',
            default: false

          validations do
            validates :config, required_keys: %i[aud], allowed_keys: ALLOWED_KEYS
            validates :aud, array_of_strings_or_string: true
            validates :file, boolean: true, allow_nil: true
          end

          def value
            {
              aud: aud,
              file: file_value || false
            }
          end
        end
      end
    end
  end
end
