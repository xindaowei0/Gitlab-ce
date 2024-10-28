# frozen_string_literal: true

module AlertManagement
  class AlertUserMention < UserMention
    ignore_column :mentioned_groups_ids_convert_to_bigint, remove_with: '17.9', remove_after: '2025-01-16'
    ignore_column :mentioned_projects_ids_convert_to_bigint, remove_with: '17.9', remove_after: '2025-01-16'
    ignore_column :mentioned_users_ids_convert_to_bigint, remove_with: '17.9', remove_after: '2025-01-16'

    belongs_to :alert, class_name: '::AlertManagement::Alert',
      foreign_key: :alert_management_alert_id,
      inverse_of: :user_mentions

    belongs_to :note
  end
end
