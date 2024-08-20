# frozen_string_literal: true

class AddPiplComplianceEmailTimestampToUsers < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def change
    add_column :user_details, :pipl_compliance_email_sent_at, :datetime_with_timezone
  end
end
