# frozen_string_literal: true

module Ci
  # A virtual model representing a pipeline variable. Used when pipeline
  # variables are handled in a non-DB storage context (e.g. object storage).
  class PipelineVariableItem
    include ActiveModel::Model
    include ActiveModel::Attributes
    include ActiveModel::Validations
    include GlobalID::Identification
    include Gitlab::Utils::StrongMemoize

    VARIABLE_TYPES = Enums::Ci::Variable::TYPES.keys.map(&:to_s).freeze
    MAX_KEY_LENGTH = 255
    MAX_VALUE_LENGTH = 500_000_000 # TODO: TBD - see https://gitlab.com/groups/gitlab-org/-/epics/19989#note_2995712282

    # If necessary, we could later move these attributes/validations into
    # a model concern to be reusable, but for now it's only used here.
    attribute :key, :string
    attribute :value, :string
    attribute :variable_type, :string, default: 'env_var'
    attribute :raw, :boolean, default: false

    validates :key,
      presence: true,
      length: { maximum: MAX_KEY_LENGTH },
      format: { with: /\A[a-zA-Z0-9_]+\z/,
                message: "can contain only letters, digits and '_'." }

    validates :value, length: { maximum: MAX_VALUE_LENGTH }
    validates :variable_type, inclusion: { in: VARIABLE_TYPES }
    validates :raw, inclusion: { in: [true, false] }

    alias_attribute :secret_value, :value
    alias_method :raw?, :raw

    # Pipeline needs to be readable for the auth check in Types::Ci::PipelineManualVariableType.
    # TODO: Could we just move the auth check to the parent pipeline Type instead?
    attr_reader :pipeline

    def initialize(pipeline:, **kwargs)
      @pipeline = pipeline

      super(**kwargs)
    end

    # An ID is required for Types::Ci::PipelineManualVariableType.
    # Since pipeline ID is globally unique and variable keys are unique within a pipeline,
    # we can create a globally unique ID with <pipeline_id> + <variable_key>.
    def id
      Digest::SHA256.hexdigest("#{pipeline.id}/#{key}")
    end
    strong_memoize_attr :id

    # This is to support integer, symbol, and string inputs
    # just like the Ci::PipelineVariable variable_type enum.
    def variable_type=(value)
      if value.is_a?(Integer)
        enum_map = Enums::Ci::Variable::TYPES.invert
        value = enum_map[value]
      end

      super(value&.to_s)
    end

    def to_hash_variable
      { key: key, value: value, public: false, file: file?, raw: raw }
    end

    def file?
      variable_type == 'file'
    end

    def hook_attrs
      { key: key, value: value }
    end
  end
end
