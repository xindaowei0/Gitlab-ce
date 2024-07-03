# frozen_string_literal: true

class CleanupOldCodeSuggestionWorkerTraces < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.2'

  def up
    job_to_remove = Sidekiq::Cron::Job.find('click_house_code_suggestion_events_cron_worker')
    job_to_remove&.destroy

    # Removes scheduled instances from Sidekiq queues
    sidekiq_remove_jobs(job_klasses: ['ClickHouse::CodeSuggestionEventsCronWorker'])
  end

  def down
    # no-op
  end
end
