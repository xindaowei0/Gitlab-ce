# frozen_string_literal: true

class AddStateToReview < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  def change
    add_column :reviews, :state, :smallint, null: true
  end
end
