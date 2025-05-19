# frozen_string_literal: true

databases = ActiveRecord::Tasks::DatabaseTasks.setup_initial_database_yaml

namespace :gitlab do
  namespace :background_migrations do
    task list: :environment do
      migrations = []
      ActiveRecord::Tasks::DatabaseTasks.for_each(databases) do |database_name|
        next if database_name.to_s == 'geo'

        model = Gitlab::Database.database_base_models[database_name]
        connection = model.connection

        Gitlab::Database::SharedModel.using_connection(connection) do
          Gitlab::Database::BackgroundMigration::BatchedMigration
            .for_gitlab_schema(Gitlab::Database.gitlab_schemas_for_connection(connection))
            .order(:id)
            .each do |migration|
              migrations << ["#{database_name}_#{migration.id}", migration.status_name]
            end
        end
      end

      max_status_length = migrations.map { |m| m.first.length }.max
      format_string = "%-#{max_status_length}s | %s\n"
      printf(format_string, 'id', 'status')
      printf(format_string, '_' * max_status_length, '_' * max_status_length)
      migrations.each do |(id, status)|
        printf(format_string, id, status)
      end
    end

    task :show, [:migration_id] => :environment do |_, args|
      database_name, id = args[:migration_id].split('_')
      model = Gitlab::Database.database_base_models[database_name]
      connection = model.connection

      Gitlab::Database::SharedModel.using_connection(connection) do
        migration = Gitlab::Database::BackgroundMigration::BatchedMigration
          .for_gitlab_schema(Gitlab::Database.gitlab_schemas_for_connection(connection))
          .find(id)

        attributes = migration.attributes
        max_status_length = attributes.keys.map(&:length).max
        format_string = "%-#{max_status_length}s | %s\n"
        attributes.each do |attr, value|
          printf(format_string, attr, value)
        end
      end
    end
  end
end
