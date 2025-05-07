# frozen_string_literal: true

class AddMemberPromotionManagementToNamespaceSettings < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def change
    add_column :namespace_settings, :enable_member_promotion_management, :boolean, default: false, null: false
  end
end
