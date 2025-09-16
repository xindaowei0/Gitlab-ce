# frozen_string_literal: true

class AddTargetProjectIdGroupIdToVregsPackagesMavenUpstreams < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  TABLE_NAME = :virtual_registries_packages_maven_upstreams

  def change
    add_column TABLE_NAME, :target_project_id, :bigint, default: nil
    add_column TABLE_NAME, :target_group_id, :bigint, default: nil
    add_column TABLE_NAME, :mode, :integer, null: false, default: 0, limit: 2
  end
end
