# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

TABLE_NAME = :boards

class AddLimitToBoardName < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def up
    change_column :boards, :name, :string, limit: 255
  end

  def down
    change_column :boards, :name, :string
  end
end
