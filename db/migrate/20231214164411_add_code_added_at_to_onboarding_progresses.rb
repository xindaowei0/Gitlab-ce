# frozen_string_literal: true

class AddCodeAddedAtToOnboardingProgresses < Gitlab::Database::Migration[2.2]
  milestone '16.7'

  def change
    add_column :onboarding_progresses, :code_added_at, :datetime_with_timezone
  end
end
