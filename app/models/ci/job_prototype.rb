# frozen_string_literal: true

module Ci
  class JobPrototype < Ci::ApplicationRecord
    include Ci::Partitionable

    self.table_name = :p_ci_job_prototypes
    self.primary_key = :id

    # POC NOTES: copied from Pipeline. There should be 1 unique prototype per partition.
    partitionable scope: ->(_) { Ci::Pipeline.current_partition_value }, partitioned: true

    # TODO: add schema that includes `options` and `id_tokens`, `secrets`, etc.
    # validates :config, json_schema: { filename: 'job_prototype_config' }

    # TODO: add other validations

    attribute :config, ::Gitlab::Database::Type::SymbolizedJsonb.new

    def self.find_or_initialize_for_seed(partition_id:, project_id:, config:)
      job_checksum = calculate_checksum_for_seed(config)

      finder_attributes = {
        partition_id: partition_id,
        project_id: project_id,
        checksum: job_checksum
      }

      prototype = find_by(**finder_attributes)
      return prototype if prototype

      new(finder_attributes.merge(config: config))
    end

    # Used when creating a pipeline. Job datastructure does not match
    # the datastructure used for persistence.
    def self.calculate_checksum_for_seed(attrs)
      # TODO: we need to filter out some attributes such as:
      # enqueue_immediately, scoped_user_id, downstream_errors, environment (?)
      attrs.hash

      # TODO: consider including a lot more data initially and scale back later if needed.
      # E.g. `when`, `allow_failure`, `coverage_regex`, and other attributes outside `options`
      # could be unique across many jobs. Later we could consider dropping columns from `p_ci_builds`
      # while retaining the unique data.
    end

    def enable_debug_trace!
      update!(debug_trace_enabled: true)
    end
  end
end
