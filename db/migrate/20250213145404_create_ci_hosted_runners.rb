# frozen_string_literal: true

class CreateCiHostedRunners < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :ci_hosted_runners, id: false do |t| # -- Factory created in EE
      t.bigint :runner_id, null: false, default: nil, primary_key: true
      t.datetime_with_timezone :created_at, null: false
      t.datetime_with_timezone :updated_at, null: false

      t.foreign_key :ci_runners, column: :runner_id, on_delete: :cascade
    end
  end
end
