# frozen_string_literal: true

class AddCompositeIdentityEnforcedToUserPreferences < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :user_preferences, :composite_identity_enforced, :boolean, default: false, null: false
  end
end
