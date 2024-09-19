# frozen_string_literal: true

# Test update to trigger CI job

class AddRetargetedToMergeRequests < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def change
    add_column :merge_requests, :retargeted, :boolean, default: false, null: false
  end
end
