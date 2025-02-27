# frozen_string_literal: true

class SwitchRecordChangeTrackingToPCiRunnerMachinesTable < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  milestone '17.10'

  def up
    # Remove current LFK trigger that is currently assigned to ci_runner_machines_archived, due to the call to
    # replace_with_partitioned_table:
    # CREATE TRIGGER ci_runner_machines_loose_fk_trigger AFTER DELETE ON ci_runner_machines_archived
    #   REFERENCING OLD TABLE AS old_table
    #   FOR EACH STATEMENT EXECUTE FUNCTION insert_into_loose_foreign_keys_deleted_records();
    drop_trigger(:ci_runner_machines_archived, :ci_runner_machines_loose_fk_trigger, if_exists: true)

    # Recreate on ci_runner_machines
    track_record_deletions(:ci_runner_machines)
  end

  def down
    untrack_record_deletions(:ci_runner_machines)

    # Mimic track_record_deletions but in a way to restore the previous state
    # (i.e. trigger on ci_runner_machines_archived but still named ci_runner_machines_loose_fk_trigger)
    execute(<<~SQL.squish)
      CREATE TRIGGER #{record_deletion_trigger_name(:ci_runner_machines)}
      AFTER DELETE ON ci_runner_machines_archived REFERENCING OLD TABLE AS old_table
      FOR EACH STATEMENT
      EXECUTE FUNCTION #{INSERT_FUNCTION_NAME}();
    SQL
  end
end
