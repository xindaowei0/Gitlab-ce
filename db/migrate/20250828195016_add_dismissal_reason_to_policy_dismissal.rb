# frozen_string_literal: true

class AddDismissalReasonToPolicyDismissal < Gitlab::Database::Migration[2.3]
  milestone '18.4'

  def up
    add_column :security_policy_dismissals, :dismissal_reason, :smallint, default: 0, null: false, if_not_exists: true
  end

  def down
    remove_column :security_policy_dismissals, :dismissal_reason, if_exists: true
  end
end
