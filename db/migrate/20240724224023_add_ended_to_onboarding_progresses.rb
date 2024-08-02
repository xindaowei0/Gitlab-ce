# frozen_string_literal: true

class AddEndedToOnboardingProgresses < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  enable_lock_retries!

  def change
    add_column :onboarding_progresses, :ended, :datetime_with_timezone
  end
end
