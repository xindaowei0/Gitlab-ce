# frozen_string_literal: true

class AddNamespacesPagesSizeLimit < ActiveRecord::Migration[5.2]
  include Gitlab::Database::MigrationHelpers

  # Set this constant to true if this migration requires downtime.
  DOWNTIME = false

  def change
    add_column :namespaces, :pages_size_limit, :bigint
  end
end
