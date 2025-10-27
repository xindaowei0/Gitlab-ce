# frozen_string_literal: true

FOREIGN_KEYS = [
  [
    "fk_rails_bc221a297a", "p_ci_build_names", "p_ci_builds",
    %w[partition_id build_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_023578ae70", "p_ci_build_sources", "p_ci_builds",
    %w[partition_id build_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_d7bd025909", "p_ci_build_tags", "p_ci_builds",
    %w[partition_id build_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_aebc78111f_p", "p_ci_build_trace_metadata", "p_ci_builds",
    %w[partition_id build_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_21d25cac1a_p", "p_ci_build_trace_metadata", "p_ci_job_artifacts",
    %w[partition_id trace_artifact_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_d739f46384_p", "p_ci_builds", "p_ci_pipelines",
    %w[partition_id commit_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_4540ead625_p", "p_ci_builds", "p_ci_pipelines",
    %w[upstream_pipeline_partition_id upstream_pipeline_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_494e57ee78_p", "p_ci_builds", "p_ci_pipelines",
    %w[auto_canceled_by_partition_id auto_canceled_by_id], %w[partition_id id],
    "nullify", "cascade"
  ],
  [
    "fk_3a9eaa254d_p", "p_ci_builds", "p_ci_stages",
    %w[partition_id stage_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_bc9ff5d0a9_p", "p_ci_builds_execution_configs", "p_ci_pipelines",
    %w[partition_id pipeline_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_e20479742e_p", "p_ci_builds_metadata", "p_ci_builds",
    %w[partition_id build_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_d4d0c0fa0f", "p_ci_job_annotations", "p_ci_builds",
    %w[partition_id job_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_f9b8550174", "p_ci_job_artifact_reports", "p_ci_job_artifacts",
    %w[partition_id job_artifact_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_c5137cb2c1_p", "p_ci_job_artifacts", "p_ci_builds",
    %w[partition_id job_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_507416c33a_p", "p_ci_pipeline_variables", "p_ci_pipelines",
    %w[partition_id pipeline_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_262d4c2d19_p", "p_ci_pipelines", "p_ci_pipelines",
    %w[auto_canceled_by_partition_id auto_canceled_by_id], %w[partition_id id],
    "nullify", "cascade"
  ],
  [
    "fk_rails_906c9a2533_p", "p_ci_pipelines_config", "p_ci_pipelines",
    %w[partition_id pipeline_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_bb490f12fe_p", "p_ci_runner_machine_builds", "p_ci_builds",
    %w[partition_id build_id], %w[partition_id id],
    "cascade", "cascade"
  ],
  [
    "fk_rails_5d4d96d44b_p", "p_ci_stages", "p_ci_pipelines",
    %w[partition_id pipeline_id], %w[partition_id id],
    "cascade", "cascade"
  ]
].freeze

ForeignKeyDefinition = Struct.new(
  :name, :constrained_table_name, :referenced_table_name, :constrained_columns,
  :referenced_columns, :on_delete_action, :on_update_action
)

class ForeignKeyCreator
  attr_reader :fk, :connection

  def initialize(fk, connection:)
    @fk = fk
    @connection = connection
  end

  def run
    return unless connection.table_exists?(fk.constrained_table_name)

    with_lock_retries do
      remove_foreign_key_if_exists(
        fk.constrained_table_name,
        fk.referenced_table_name,
        name: fk.name,
        reverse_lock_order: true
      )
    end

    add_concurrent_partitioned_foreign_key(
      fk.constrained_table_name,
      fk.referenced_table_name,
      column: fk.constrained_columns,
      target_column: fk.referenced_columns,
      reverse_lock_order: true,
      on_update: fk.on_update_action,
      on_delete: fk.on_delete_action,
      name: fk.name,
      validate: false
    )

    cleanup_orphaned_rows

    add_concurrent_partitioned_foreign_key(
      fk.constrained_table_name,
      fk.referenced_table_name,
      column: fk.constrained_columns,
      target_column: fk.referenced_columns,
      reverse_lock_order: true,
      on_update: fk.on_update_action,
      on_delete: fk.on_delete_action,
      name: fk.name,
      validate: true
    )
  end

  private

  delegate :transaction_open?, :remove_foreign_key, :execute, to: :connection

  def with_lock_retries(&block)
    Gitlab::Database::WithLockRetries.new(
      klass: self.class,
      logger: Gitlab::AppLogger,
      connection: connection
    ).run(raise_on_exhaustion: true, &block)
  end

  def remove_foreign_key_if_exists(source, target = nil, **kwargs)
    reverse_lock_order = kwargs.delete(:reverse_lock_order)
    return unless foreign_key_exists?(source, target, **kwargs)

    if target && reverse_lock_order && transaction_open?
      execute("LOCK TABLE #{target}, #{source} IN ACCESS EXCLUSIVE MODE")
    end

    if target
      remove_foreign_key(source, target, **kwargs)
    else
      remove_foreign_key(source, **kwargs)
    end
  end

  def foreign_key_exists?(source, target = nil, **options)
    fks = ::Gitlab::Database::PostgresForeignKey.by_constrained_table_name_or_identifier(source)

    fks = fks.by_referenced_table_name(target) if target
    fks = fks.by_name(options[:name]) if options[:name]
    fks = fks.by_constrained_columns(options[:column]) if options[:column]
    fks = fks.by_referenced_columns(options[:primary_key]) if options[:primary_key]
    fks = fks.by_on_delete_action(options[:on_delete]) if options[:on_delete]

    fks.exists?
  end

  def add_concurrent_partitioned_foreign_key(source, target, column:, **options)
    options.reverse_merge!({
      target_column: :id,
      on_delete: :cascade,
      on_update: nil,
      name: nil,
      validate: true,
      reverse_lock_order: false,
      column: column
    })

    options[:name] ||= concurrent_partitioned_foreign_key_name(source, column)
    check_options = options.slice(:column, :on_delete, :on_update, :name)
    check_options[:primary_key] = options[:target_column]

    return if foreign_key_exists?(source, target, **check_options)

    ::Gitlab::Database::PostgresPartitionedTable.each_partition(source) do |partition|
      add_concurrent_foreign_key(partition.identifier, target, **options)
    end

    # If we are to add the FK on the parent table now, it will trigger
    # the validation on all partitions. The helper must be called one
    # more time with `validate: true` after the FK is valid on all partitions.
    return unless options[:validate]

    options[:allow_partitioned] = true
    add_concurrent_foreign_key(source, target, **options)
  end

  def add_concurrent_foreign_key(source, target, column:, **options)
    options.reverse_merge!({
      on_delete: :cascade,
      on_update: nil,
      target_column: :id,
      validate: true,
      reverse_lock_order: false,
      allow_partitioned: false,
      column: column
    })

    options[:primary_key] = options[:target_column]
    check_options = options.slice(:column, :on_delete, :on_update, :name, :primary_key)

    unless foreign_key_exists?(source, target, **check_options)
      execute_add_concurrent_foreign_key(source, target, options)
    end

    return unless options[:validate]

    disable_statement_timeout do
      execute("ALTER TABLE #{source} VALIDATE CONSTRAINT #{options[:name]};")
    end
  end

  def execute_add_concurrent_foreign_key(source, target, options)
    # Using NOT VALID allows us to create a key without immediately
    # validating it. This means we keep the ALTER TABLE lock only for a
    # short period of time. The key _is_ enforced for any newly created
    # data.
    not_valid = 'NOT VALID'
    lock_mode = 'SHARE ROW EXCLUSIVE'

    if table_partitioned?(source)
      not_valid = ''
      lock_mode = 'ACCESS EXCLUSIVE'
    end

    with_lock_retries do
      execute("LOCK TABLE #{target}, #{source} IN #{lock_mode} MODE") if options[:reverse_lock_order]
      execute(<<~SQL.squish)
        ALTER TABLE #{source}
        ADD CONSTRAINT #{options[:name]}
        FOREIGN KEY (#{multiple_columns(options[:column])})
        REFERENCES #{target} (#{multiple_columns(options[:target_column])})
        #{on_update_statement(options[:on_update])}
        #{on_delete_statement(options[:on_delete])}
        #{not_valid};
      SQL
    end
  end

  def table_partitioned?(table_name)
    Gitlab::Database::PostgresPartitionedTable
      .find_by_name_in_current_schema(table_name)
      .present?
  end

  def multiple_columns(columns, separator: ', ')
    Array.wrap(columns).join(separator)
  end

  def on_delete_statement(on_delete)
    return '' if on_delete.blank?
    return 'ON DELETE SET NULL' if on_delete.to_sym == :nullify

    "ON DELETE #{on_delete.upcase}"
  end

  def on_update_statement(on_update)
    return '' if on_update.blank?
    return 'ON UPDATE SET NULL' if on_update.to_sym == :nullify

    "ON UPDATE #{on_update.upcase}"
  end

  def disable_statement_timeout
    execute('SET statement_timeout TO 0')

    yield
  ensure
    execute('RESET statement_timeout')
  end

  def cleanup_orphaned_rows
    constrained_relation.each_batch do |batch|
      query = referenced_relation
        .where("#{fk.referenced_table_name}.#{fk.referenced_columns[0]} = #{fk.constrained_table_name}.#{fk.constrained_columns[0]}")
        .where("#{fk.referenced_table_name}.#{fk.referenced_columns[1]} = #{fk.constrained_table_name}.#{fk.constrained_columns[1]}")
        .select(1)

      scope = batch
        .where("#{fk.constrained_table_name}.#{fk.constrained_columns[1]} IS NOT NULL")
        .where('NOT EXISTS (?)', query)

      if fk.on_delete_action == 'cascade'
        scope.delete_all
      else
        scope.update_all(fk.constrained_columns[0] => nil, fk.constrained_columns[1] => nil)
      end
    end
  end

  def constrained_relation
    @constrained_relation ||= define_batchable_model(
      fk.constrained_table_name, connection: connection
    )
  end

  def referenced_relation
    @referenced_relation ||= define_batchable_model(
      fk.referenced_table_name, connection: connection
    )
  end

  def define_batchable_model(table_name, connection:, primary_key: nil, base_class: ActiveRecord::Base)
    klass = Class.new(base_class) do
      include EachBatch

      self.table_name = table_name
      self.inheritance_column = :_type_disabled
    end

    klass.primary_key = primary_key || connection.primary_keys(table_name).find { |key| key.exclude?('partition_id') }
    klass.connection = connection
    klass
  end
end

databases = ActiveRecord::Tasks::DatabaseTasks.setup_initial_database_yaml

def each_database(databases, include_geo: false)
  ActiveRecord::Tasks::DatabaseTasks.for_each(databases) do |database|
    next if database == 'embedding'
    next if database == 'jh'
    next if !include_geo && database == 'geo'

    yield database
  end
end

namespace :gitlab do
  namespace :fk do
    namespace :recreate do
      each_database(databases) do |database_name|
        desc 'GitLab | FK | Recreate foreign keys'
        task database_name => :environment do
          Gitlab::Database::EachDatabase.each_connection(only: database_name) do |connection, _name|
            FOREIGN_KEYS.each do |attrs|
              fk = ForeignKeyDefinition.new(*attrs)

              Gitlab::AppLogger.info("Starting to recreate foreign key: #{fk.name}")
              ForeignKeyCreator.new(fk, connection: connection).run
              Gitlab::AppLogger.info("Foreign key successfully recreated: #{fk.name}")
            end
          end
        end
      end
    end
  end
end
