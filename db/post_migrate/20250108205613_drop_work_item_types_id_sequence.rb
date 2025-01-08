# frozen_string_literal: true

class DropWorkItemTypesIdSequence < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def up
    connection.execute(<<~SQL)
      DROP SEQUENCE IF EXISTS work_item_types_id_seq CASCADE;
    SQL
  end

  def down
    # no-op
    # In https://gitlab.com/gitlab-org/gitlab/-/merge_requests/166678 we stopped using the sequence
    # We cannot make this migration reversible because we cannot query the last value of the sequence
    # in the same migration that alters the structure of the DB.
  end
end
