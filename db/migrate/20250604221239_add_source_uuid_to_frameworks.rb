# frozen_string_literal: true

class AddSourceUuidToFrameworks < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    with_lock_retries do
      add_column :compliance_management_frameworks, :source_uuid, :uuid
    end
  end

  def down
    with_lock_retries do
      remove_column :compliance_management_frameworks, :source_uuid, if_exists: true
    end
  end
end
