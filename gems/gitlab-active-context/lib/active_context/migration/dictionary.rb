# frozen_string_literal: true

module ActiveContext
  class Migration
    class Dictionary
      Error = Class.new(StandardError)
      DuplicateVersionError = Class.new(Error)
      InvalidMigrationNameError = Class.new(Error)

      class << self
        def migrations_paths
          Array(ActiveContext::Config.migrations_paths)
        end

        def instance
          @instance ||= new
        end

        delegate :migrations, to: :instance
      end

      def initialize
        @migrations = {}
        load_migrations
      end

      # Returns all migrations sorted by version
      def migrations
        @migrations.sort_by { |version, _| version }.map(&:last)
      end

      # Find a specific migration by version
      def find_by_version(version)
        @migrations[version.to_s]
      end

      # Returns true if all migrations in the DB have been applied
      # def all_migrations_completed?
      #   pending_migrations.empty?
      # end

      # Returns migrations that haven't been completed in the database
      # def pending_migrations
      #   migrations.reject do |migration|
      #     state = Ai::ActiveContextMigration.find_by(version: migration.version)
      #     state&.completed?
      #   end
      # end

      private

      def load_migrations
        migration_files.each do |file|
          version, name = parse_migration_file(file)

          # Define the migration in a namespace
          migration_module = Module.new
          ActiveContext::Migration.const_set(:"V#{version}", migration_module)

          # Evaluate the migration file content within the namespace
          migration_content = File.read(file)
          migration_module.module_eval(migration_content)

          klass_name = name.camelize
          begin
            # Look up the class within our namespace
            klass = migration_module.const_get(klass_name, false)
          rescue NameError
            raise InvalidMigrationNameError, "Could not find migration class '#{klass_name}' in #{file}"
          end

          if @migrations.key?(version)
            raise DuplicateVersionError, "Multiple migrations have the version number #{version}"
          end

          @migrations[version] = klass
        end
      end

      def migration_files
        self.class.migrations_paths.flat_map do |path|
          Dir[File.join(path, '*.rb')]
        end
      end

      def parse_migration_file(filename)
        basename = File.basename(filename, '.rb')

        if basename =~ /\A([0-9]{14})_(.+)\z/
          version = ::Regexp.last_match(1)
          name = ::Regexp.last_match(2)
          [version, name]
        else
          raise InvalidMigrationNameError,
            "Invalid migration file name format: #{basename}. Expected format: YYYYMMDDHHMMSS_name.rb"
        end
      end
    end
  end
end
