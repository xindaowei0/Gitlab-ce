# frozen_string_literal: true

class AddEmailDataToArkoseSessions < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :arkose_sessions, :email_domain, :text, null: true, if_not_exists: true
      add_column :arkose_sessions, :email_first_seen_at, :timestamptz, null: true, if_not_exists: true
      add_column :arkose_sessions, :email_risk_score, :integer, null: true, if_not_exists: true
      add_column :arkose_sessions, :email_domain_registered_on, :date, null: true, if_not_exists: true
      add_column :arkose_sessions, :email_domain_is_disposable, :boolean, null: false, default: false,
        if_not_exists: true
    end

    add_text_limit :arkose_sessions, :email_domain, 255
  end

  def down
    with_lock_retries do
      remove_column :arkose_sessions, :email_domain, if_exists: true
      remove_column :arkose_sessions, :email_first_seen_at, if_exists: true
      remove_column :arkose_sessions, :email_risk_score, if_exists: true
      remove_column :arkose_sessions, :email_domain_registered_on, if_exists: true
      remove_column :arkose_sessions, :email_domain_is_disposable, if_exists: true
    end
  end
end
