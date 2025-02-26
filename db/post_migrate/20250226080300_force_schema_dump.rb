# frozen_string_literal: true

class ForceSchemaDump < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    # no-op, this migration is only meant to force a `structure.sql` update.
    # This fixes the `db:check-migrations` pipeline failure due to an unexpected
    # change in the schema dump whenever a new migration is run.
  end
end
