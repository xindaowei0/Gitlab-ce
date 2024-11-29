# frozen_string_literal: true

class UpdateDefaultRetriesLeftForZoekt < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    change_column_default(:zoekt_tasks, :retries_left, from: 5, to: 3)
    change_column_default(:zoekt_repositories, :retries_left, from: 10, to: 3)
  end
end
