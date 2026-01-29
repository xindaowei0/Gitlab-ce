# frozen_string_literal: true

class MakeFindingNotNullOnVulnRepInfo < Gitlab::Database::Migration[2.3]
  DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = ['20251215165934']
  milestone '18.9'

  disable_ddl_transaction!

  def up
    add_not_null_constraint :vulnerability_representation_information, :vulnerability_occurrence_id, validate: false
  end

  def down
    remove_not_null_constraint :vulnerability_representation_information, :vulnerability_occurrence_id
  end
end
