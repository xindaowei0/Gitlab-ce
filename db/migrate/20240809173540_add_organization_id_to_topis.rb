# frozen_string_literal: true

class AddOrganizationIdToTopis < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  # This is designed to fail in CI, just to catch the places we are creating topics
  def change
    add_column :topics, :organization_id, :bigint
  end
end
