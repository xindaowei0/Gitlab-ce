# frozen_string_literal: true

class AddOnboardingExperienceToUserDetails < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def change
    add_column :user_details, :onboarding_experience, :boolean, default: false, null: false
  end
end
