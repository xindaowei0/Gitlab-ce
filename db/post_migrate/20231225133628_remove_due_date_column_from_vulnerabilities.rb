# frozen_string_literal: true

class RemoveDueDateColumnFromVulnerabilities < Gitlab::Database::Migration[2.2]
  milestone '16.8'

  def up
    remove_column :vulnerabilities, :due_date
  end

  def down
    add_column :vulnerabilities, :due_date, :date
  end
end
