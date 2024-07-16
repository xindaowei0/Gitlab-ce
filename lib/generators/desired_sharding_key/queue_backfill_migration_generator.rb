# frozen_string_literal: true

# require 'generators/batched_background_migration'

module DesiredShardingKey
  class QueueBackfillMigrationGenerator < BatchedBackgroundMigration::BatchedBackgroundMigrationGenerator
    class_option :backfill_via_table, type: :string, required: true, desc: "Table to copy the sharding key from"
    class_option :backfill_via_column, type: :string, required: true, desc: "Column to copy the sharding key from"
    class_option :backfill_via_foreign_key, type: :string, required: true, desc: "Foreign key to look up the parent record"
    class_option :gitlab_schema, type: :string, require: true, desc: "The GitLab schema"
    class_option :first_migration_number, type: :string, require: false, desc: "First migration number"
    class_option :finalize_after, type: :string, require: true, desc: 'Estimated date this migration can be finalized'

    private

    # Copied from Rails::Generators::Migration
    def migration_template(source, destination, config = {})
      set_migration_assigns!(destination)
      context = instance_eval("binding")

      dir, base = File.split(destination)
      numbered_destination = File.join(dir, ["%migration_number%", base].join("_"))

      file = create_migration numbered_destination, nil, config do
        ERB.new(Keeps::BackfillDesiredShardingKeySmallTable::TEMPLATES[source], trim_mode: "-", eoutvar: "@output_buffer").result(context)
      end
      Rails::Generators.add_generated_file(file)
    end

    # Copied from Rails::Generators::NamedBase
    no_tasks do
      def template(source, *args, &block)
        inside_template do
          config = args.last.is_a?(Hash) ? args.pop : {}
          destination = args.first

          context = config.delete(:context) || instance_eval("binding")

          file = create_file destination, nil, config do
            capturable_erb = CapturableERB.new(Keeps::BackfillDesiredShardingKeySmallTable::TEMPLATES[source], trim_mode: "-", eoutvar: "@output_buffer")
            content = capturable_erb.tap do |erb|
              erb.filename = source
            end.result(context)
            content = yield(content) if block
            content
          end
          Rails::Generators.add_generated_file(file)
        end
      end
    end

    def backfill_via_table
      options[:backfill_via_table]
    end

    def backfill_via_column
      options[:backfill_via_column]
    end

    def backfill_via_foreign_key
      options[:backfill_via_foreign_key]
    end

    def gitlab_schema
      options[:gitlab_schema]
    end

    def first_migration_number
      options[:first_migration_number]
    end

    def finalize_after
      options[:finalize_after]
    end
  end
end
