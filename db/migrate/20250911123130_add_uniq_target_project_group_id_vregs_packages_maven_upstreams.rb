# frozen_string_literal: true

class AddUniqTargetProjectGroupIdVregsPackagesMavenUpstreams < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.5'

  TABLE_NAME = :virtual_registries_packages_maven_upstreams

  TARGET_PROJECT_IDX_NAME = 'uniq_vregs_pkgs_mvn_upstreams_group_id_target_project_id'
  TARGET_GROUP_IDX_NAME = 'uniq_vregs_pkgs_mvn_upstreams_group_id_target_group_id'

  def up
    add_concurrent_index TABLE_NAME,
      [:group_id, :target_project_id],
      where: 'target_project_id IS NOT NULL',
      unique: true,
      name: TARGET_PROJECT_IDX_NAME
    add_concurrent_index TABLE_NAME,
      [:group_id, :target_group_id],
      where: 'target_group_id IS NOT NULL',
      unique: true,
      name: TARGET_GROUP_IDX_NAME
  end

  def down
    remove_concurrent_index_by_name TABLE_NAME, TARGET_GROUP_IDX_NAME
    remove_concurrent_index_by_name TABLE_NAME, TARGET_PROJECT_IDX_NAME
  end
end
