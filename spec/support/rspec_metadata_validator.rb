# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- There is no product domain for this class.
class RspecMetadataValidator
  KNOWN_METADATA = [
    :description,
    :description_args,
    :described_class,
    :example_group,
    :parent_example_group,
    :execution_result,
    :last_run_status,
    :file_path,
    :absolute_file_path,
    :rerun_file_path,
    :full_description,
    :line_number,
    :location,
    :scoped_id,
    :block,
    :shared_group_inclusion_backtrace,
    :feature_category,
    :with_license,
    :type,
    :level,
    :retry_attempts,
    :retry_exceptions
  ].freeze

  class UnknownMetadataError < RuntimeError
    def initialize(keys)
      super(<<~MSG)
        Following metadata keys are unknown: #{keys}
        Please fix the key name or update the 'KNOWN_METADATA' constant.
      MSG
    end
  end

  def self.validate!(metadata)
    extra_keys = metadata.keys - KNOWN_METADATA

    return unless extra_keys.any?

    raise UnknownMetadataError, extra_keys
  end
end
# rubocop:enable Gitlab/NamespacedClass
