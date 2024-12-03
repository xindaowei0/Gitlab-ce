# frozen_string_literal: true

class AddDependencyProxyScopesToDeployTokens < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :deploy_tokens, :read_dependency_proxy, :boolean, default: false, null: false
    add_column :deploy_tokens, :write_dependency_proxy, :boolean, default: false, null: false
  end
end
