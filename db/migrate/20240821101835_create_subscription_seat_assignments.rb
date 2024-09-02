# frozen_string_literal: true

class CreateSubscriptionSeatAssignments < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def change
    create_table :subscription_seat_assignments do |t| # rubocop:disable Migration/EnsureFactoryForTable -- https://gitlab.com/gitlab-org/gitlab/-/issues/468630
      t.references :namespace, null: false
      t.references :user, null: false
      t.datetime_with_timezone :last_activity_on, default: -> { 'NOW()' }
      t.timestamps_with_timezone null: false

      t.index [:namespace_id, :user_id],
        name: 'index_subscription_seat_assignments_on_namespace_id_and_user_id',
        unique: true
    end
  end
end
