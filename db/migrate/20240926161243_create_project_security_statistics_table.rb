# frozen_string_literal: true

class CreateProjectSecurityStatisticsTable < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    create_table :project_security_statistics, primary_key: :project_id do |t| # rubocop:disable Migration/EnsureFactoryForTable -- False positive
      t.integer :vulnerability_count, default: 0, null: false
    end
  end
end
