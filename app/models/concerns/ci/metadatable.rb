# frozen_string_literal: true

module Ci
  ##
  # This module implements methods that need to read and write
  # metadata for CI/CD entities.
  #
  module Metadatable
    extend ActiveSupport::Concern

    included do
      has_one :metadata,
        ->(build) { where(partition_id: build.partition_id) },
        class_name: 'Ci::BuildMetadata',
        foreign_key: :build_id,
        partition_foreign_key: :partition_id,
        inverse_of: :build,
        autosave: true
      
      has_one :job_info,
        ->(build) { where(partition_id: build.partition_id) },
        class_name: 'Ci::JobInfo',
        foreign_key: :job_id,
        partition_foreign_key: :partition_id,
        inverse_of: :job,
        autosave: true

      belongs_to :prototype, class_name: 'Ci::JobPrototype', autosave: true

      accepts_nested_attributes_for :metadata

      delegate :environment_auto_stop_in, to: :metadata, prefix: false, allow_nil: true

      before_validation :ensure_metadata, on: :create

      scope :with_project_and_metadata, -> do
        joins(:metadata).includes(:metadata).preload(:project)
      end
    end

    def has_exposed_artifacts?
      !!metadata&.has_exposed_artifacts?
    end

    def ensure_metadata
      metadata || build_metadata(project: project)
    end

    def timeout_value
      if prototype.present?
        job_info.timeout
      else
        metadata&.timeout
      end
    end

    def update_timeout_state
      timeout = timeout_with_highest_precedence

      return unless timeout

      # If we have prototype data we are splitting p_ci_builds_metadata between prototype record
      # and `p_ci_job_infos`.
      if prototype.present?
        job_info.update(timeout: timeout.value, timeout_source: timeout.source)
      else
        ensure_metadata.update(timeout: timeout.value, timeout_source: timeout.source)
      end
    end

    def degenerated?
      self.options.blank?
    end

    def degenerate!
      self.class.transaction do
        self.update!(options: nil, yaml_variables: nil)
        self.needs.all.delete_all
        self.metadata&.destroy
        yield if block_given?
      end
    end

    def exit_code
      if prototype.present?
        job_info&.exit_code
      else
        metadata&.exit_code
      end
    end

    def exit_code=(value)
      return unless value

      safe_value = value.to_i.clamp(0, Gitlab::Database::MAX_SMALLINT_VALUE)

      if prototype.present?
        job_info.exit_code = safe_value
      else
        ensure_metadata.exit_code = safe_value
      end
    end

    def options
      read_metadata_attribute(:options, :config_options, :options, {})
    end

    def yaml_variables
      read_metadata_attribute(:yaml_variables, :config_variables, :yaml_variables, [])
    end

    def options=(value)
      raise "this data is immutable" if Feature.enabled?(:ci_job_prototypes, project)

      write_metadata_attribute(:options, :config_options, value)

      # TODO: ensure this data gets persisted in `p_ci_builds_info` if intrinsic and mutable
      ensure_metadata.tap do |metadata|
        # Store presence of exposed artifacts in build metadata to make it easier to query
        metadata.has_exposed_artifacts = value&.dig(:artifacts, :expose_as).present?
        metadata.environment_auto_stop_in = value&.dig(:environment, :auto_stop_in)
      end
    end

    def yaml_variables=(value)
      raise "this data is immutable" if Feature.enabled?(:ci_job_prototypes, project)

      write_metadata_attribute(:yaml_variables, :config_variables, :yaml_variables, value)
    end

    def interruptible
      if prototype.present?
        job_info&.interruptible
      else
        metadata&.interruptible
      end
    end

    def interruptible=(value)
      raise "this data is immutable" if Feature.enabled?(:ci_job_prototypes, project)

      ensure_metadata.interruptible = value
    end

    def id_tokens
      read_metadata_attribute(nil, :id_tokens, :id_tokens, {})
    end

    def id_tokens?
      id_tokens.present?
    end

    def id_tokens=(value)
      raise "this data is immutable" if Feature.enabled?(:ci_job_prototypes, project)

      ensure_metadata.id_tokens = value
    end

    def enable_debug_trace!
      if prototype.present?
        prototype.enable_debug_trace!
      else
        ensure_metadata.enable_debug_trace!
      end
    end

    def debug_trace_enabled?
      if prototype.present?
        prototype.debug_trace_enabled?
      else
        metadata&.debug_trace_enabled?
      end
    end

    def enqueue_immediately?
      !!options[:enqueue_immediately]
    end

    def set_enqueue_immediately!
      # ensures that even if `config_options: nil` in the database we set the
      # new value correctly.
      self.options = options.merge(enqueue_immediately: true)
    end

    private

    def read_metadata_attribute(legacy_key, metadata_key, prototype_key, default_value = nil)
      (legacy_key && read_attribute(legacy_key)) ||
        (prototype&.config && prototype.config[prototype_key]) ||
        metadata&.read_attribute(metadata_key) ||
        default_value
    end

    # TODO: remove this after feature flag ci_job_prototypes is removed.
    def write_metadata_attribute(legacy_key, metadata_key, value)
      ensure_metadata.write_attribute(metadata_key, value)
      write_attribute(legacy_key, nil)
    end

    # ----- TIMEOUT METHODS -----
    def timeout_with_highest_precedence
      [(job_timeout || project_timeout), runner_timeout].compact.min_by(&:value)
    end

    def project_timeout
      strong_memoize(:project_timeout) do
        BuildTimeout.new(project&.build_timeout, :project_timeout_source)
      end
    end

    def job_timeout
      return unless options

      strong_memoize(:job_timeout) do
        if timeout_from_options = options[:job_timeout]
          BuildTimeout.new(timeout_from_options, :job_timeout_source)
        end
      end
    end

    def runner_timeout
      return unless runner_timeout_set?

      strong_memoize(:runner_timeout) do
        BuildTimeout.new(runner.maximum_timeout, :runner_timeout_source)
      end
    end

    def runner_timeout_set?
      runner&.maximum_timeout.to_i > 0
    end
  end
end

Ci::Metadatable.prepend_mod_with('Ci::Metadatable')
