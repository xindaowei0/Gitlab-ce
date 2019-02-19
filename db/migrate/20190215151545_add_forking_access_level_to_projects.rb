# frozen_string_literal: true

class AddForkingAccessLevelToProjects < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  disable_ddl_transaction!

  def up
    add_column_with_default :projects, :forking_access_level, :integer, default: ::Gitlab::ForkingAccessLevel::ALLOW_FORKS, allow_null: false
  end

  def down
    remove_column :projects, :forking_access_level
  end
end
