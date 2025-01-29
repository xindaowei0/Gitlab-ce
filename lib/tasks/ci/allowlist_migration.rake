# frozen_string_literal: true

namespace :ci do
  namespace :job_tokens do
    namespace :allowlist do
      desc "CI | Job Tokens | Allowlist | Autopopulate allowlist from authorization log entries"
      task autopopulate_and_enforce: :environment do
        require_relative './allowlist_migration_task'

        task = Tasks::Ci::AllowlistMigrationTask.new

        if task.valid_configuration?
          task.preview_notice if task.preview?
          task.migrate!
        else
          task.configuration_error
        end
      end
    end
  end
end
