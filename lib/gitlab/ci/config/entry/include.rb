# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents a single include.
        #
        class Include < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Validatable
          include ::Gitlab::Config::Entry::Configurable
          include ::Gitlab::Config::Entry::Attributable

          ALLOWED_KEYS = %i[local file remote template component artifact inputs job project ref rules integrity].freeze

          validations do
            validates :config, hash_or_string: true
            validates :config, allowed_keys: ALLOWED_KEYS

            validate do
              next unless config.is_a?(Hash)

              if config[:artifact] && config[:job].blank?
                errors.add(:config, "must specify the job where to fetch the artifact from")
              end

              if config[:project] && config[:file].blank?
                errors.add(:config, "must specify the file where to fetch the config from")
              end

              if config[:integrity] && config[:remote].blank?
                errors.add(:config, "integrity can only be specified for remote includes")
              end

              validate_integrity if config[:integrity]
            end

            with_options allow_nil: true do
              validates :rules, array_of_hashes: true
            end
          end

          entry :rules, ::Gitlab::Ci::Config::Entry::Include::Rules,
            description: 'List of evaluable Rules to determine file inclusion.',
            inherit: false

          attributes :rules

          def skip_config_hash_validation?
            true
          end

          private

          def validate_integrity
            return unless config[:integrity].is_a?(String)

            unless config[:integrity].start_with?('sha256-')
              errors.add(:config, "integrity hash must start with 'sha256-'")
            end

            hash = config[:integrity].delete_prefix('sha256-')
            unless valid_base64?(hash)
              errors.add(:config, "integrity hash must be base64 encoded")
            end
          end

          def valid_base64?(string)
            Base64.strict_decode64(string)
            true
          rescue ArgumentError
            false
          end
        end
      end
    end
  end
end
