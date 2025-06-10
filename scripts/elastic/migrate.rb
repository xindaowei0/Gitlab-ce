#!/usr/bin/env ruby
# frozen_string_literal: true

# This script is designed to manage Elasticsearch migrations for GitLab.
# It allows developers to selectively run or rollback advanced search migrations
# during development. The rollback does not revert any data changes, only the migration state in the index.
# The script uses the 'fzf' command-line fuzzy finder for interactive selection of migration files.
#
# Examples:
# ---------
#
# 1. Running migrations:
#    $ ./scripts/elastic/migrate.rb
#    This will show a list of pending migrations and allow you to select which ones to apply.
#
# 2. Rolling back migrations:
#    $ ./scripts/elastic/migrate.rb -t down
#    This will show a list of completed migrations and allow you to select which ones to rollback.
#
# 3. Dry run mode:
#    $ ./scripts/elastic/migrate.rb -n
#    This will show what actions would be taken without actually running them.
#
# 4. Debug mode:
#    $ ruby scripts/elastic/migrate.rb --debug
#    This will run the script with additional debug output for troubleshooting.
#
# This script is intentionally restricted to development and test environments.
# It should never be used in production as improper rollbacks could lead to data
# inconsistencies.

require 'optparse'

class ElasticMigrate
  SCRIPT_NAME = File.basename($PROGRAM_NAME)
  ALLOWED_ENVIRONMENTS = %w[development test].freeze

  def require_commands!(*commands)
    missing_commands = commands.reject { |command| system("command", "-v", command, out: File::NULL) }

    abort("This script requires #{missing_commands.join(', ')} to be installed.") unless missing_commands.empty?
  end

  def parse_options
    options = {
      task: :up,
      dry_run: false
    }
    OptionParser.new do |opts|
      opts.banner = "Usage: #{SCRIPT_NAME} [options]"

      opts.on('--debug', 'Enable debug mode') do |v|
        options[:debug] = v
      end
      opts.on('-n', '--dry-run', 'Show commands without executing them') do |v|
        options[:dry_run] = v
      end
      opts.on('-t', '--task [up|down]', [:up, :down], 'Set task - "up" to migrate forward, "down" to rollback') do |v|
        options[:task] = v
      end
    end.parse!

    options
  end

  def prompt(list, prompt:, multi: false, reverse: false)
    arr = list.join("\n")

    fzf_args = [].tap do |args|
      args << '--layout="reverse"'
      args << '--height=30%'
      args << '--multi' if multi
      args << '--tac' if reverse
    end

    output = IO.popen("echo \"#{arr}\" | fzf #{fzf_args.join(' ')} --prompt=\"#{prompt}\"", &:readlines)
    return [] unless output

    selection = output.join.strip

    return selection unless multi

    selection.split("\n")
  end

  def es_helper
    @es_helper ||= Gitlab::Elastic::Helper.default
  end

  def check_environment!
    rails_env = ENV['RAILS_ENV'] || 'development'

    return if ALLOWED_ENVIRONMENTS.include?(rails_env)

    puts "This script can only be run in #{ALLOWED_ENVIRONMENTS.join(', ')} environments."
    puts "Current environment: #{rails_env}"
    exit 1
  end

  def check_elasticsearch!
    unless Gitlab::CurrentSettings.elasticsearch_indexing?
      puts 'Elasticsearch indexing is not enabled. Please check your GitLab configuration.'
      exit 1
    end

    unless es_helper.ping?
      puts 'Could not connect to Elasticsearch cluster. Please check your configuration.'
      exit 1
    end

    return if es_helper.migrations_index_exists?

    puts 'Migrations index does not exist.'
    exit 1
  end

  # rubocop:disable Metrics/CyclomaticComplexity,Metrics/PerceivedComplexity -- developer only script
  def execute
    check_environment!
    options = parse_options
    puts "Options: #{options.inspect}" if options[:debug]

    begin
      require File.expand_path('../../config/environment', __dir__)

      check_elasticsearch!

      migrations = case options[:task]
                   when :up
                     load_pending_migrations
                   when :down
                     load_completed_migrations
                   end

      if migrations.empty?
        puts "No #{options[:task] == :up ? 'pending' : 'completed'} migrations found."
        exit 0
      end

      migration_display = migrations.map do |migration|
        "#{migration.version} - #{migration.name}"
      end

      selected = prompt(
        migration_display.reverse,
        prompt: "Select migrations to #{options[:task] == :up ? 'run' : 'rollback'} (press tab to select multiple)> ",
        multi: true
      )

      if selected.empty?
        puts "No migrations selected."
        exit 0
      end

      puts "Selected migrations: #{selected.inspect}" if options[:debug]

      selected_versions = selected.map { |s| s.split(' - ').first.to_i }
      selected_migrations = migrations.select { |m| selected_versions.include?(m.version) }

      sorted_migrations = selected_migrations.sort_by(&:version)
      sorted_migrations = selected_migrations.reverse if options[:task] == :down

      sorted_migrations.each do |migration|
        process_migration(migration, options)
      end
    rescue StandardError => e
      puts "Error: #{e.message}"
      puts e.backtrace.join("\n") if options[:debug]
      exit 1
    end
  end
  # rubocop:enable Metrics/CyclomaticComplexity,Metrics/PerceivedComplexity

  private

  def load_pending_migrations
    Elastic::DataMigrationService.pending_migrations
  end

  def load_completed_migrations
    completed_versions = Elastic::MigrationRecord.completed_versions
    Elastic::DataMigrationService.migrations(exclude_skipped: true).select do |m|
      next if m.obsolete?

      completed_versions.include?(m.version)
    end
  end

  def process_migration(migration, options)
    if options[:task] == :up
      run_migration(migration, options[:dry_run], options[:debug])
    else
      rollback_migration(migration, options[:dry_run])
    end
  end

  def run_migration(migration, dry_run, debug)
    puts "Running migration: #{migration.version} - #{migration.name}"

    if dry_run
      puts "[dry-run] Would run migration #{migration.name}"
      return
    end

    original_completed = Elastic::MigrationRecord.completed_versions

    migrations_to_mark = Elastic::DataMigrationService.migrations(exclude_skipped: true).select do |m|
      m.version < migration.version && original_completed.exclude?(m.version)
    end

    begin
      migrations_to_mark.each do |m|
        puts "Temporarily marking migration #{m.version} - #{m.name} state to completed: true" if debug
        m.save!(completed: true)
      end

      worker = Elastic::MigrationWorker.new
      result = worker.perform

      puts result ? 'Migration started. Check elasticsearch.log for progress' : 'No migration processed'
    ensure
      migrations_to_mark.each do |m|
        puts "Restoring migration #{m.version} - #{m.name} state to completed: false" if debug
        m.save!(completed: false)
      end
    end
  end

  def rollback_migration(migration, dry_run)
    puts "Rolling back migration: #{migration.version} - #{migration.name}"

    if dry_run
      puts "[dry-run] Would remove migration #{migration.name} from Elasticsearch migrations index"
      return
    end

    index_name = es_helper.migrations_index_name

    begin
      migration_state = migration.load_from_index

      unless migration_state
        puts "Warning: Migration record not found in Elasticsearch index. It may already be rolled back."
        return
      end

      es_helper.client.delete(index: index_name, id: migration.version, refresh: true)
      Elastic::DataMigrationService.drop_migration_has_finished_cache!(migration)

      puts "Successfully rolled back migration: #{migration.name}"
    rescue StandardError => e
      puts "Error rolling back migration: #{e.message}"
      raise
    end
  end
end

if File.identical?(__FILE__, $PROGRAM_NAME)
  migrator = ElasticMigrate.new
  migrator.require_commands!('fzf')
  migrator.execute
end
