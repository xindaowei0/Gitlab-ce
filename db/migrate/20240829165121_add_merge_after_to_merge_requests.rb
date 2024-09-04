# frozen_string_literal: true

class AddMergeAfterToMergeRequests < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  def change
    add_column :merge_requests, :merge_after, :datetime_with_timezone, default: nil
  end
end
