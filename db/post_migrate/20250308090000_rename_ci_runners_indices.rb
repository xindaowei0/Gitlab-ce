# frozen_string_literal: true

class RenameCiRunnersIndices < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  RENAMED_TABLES_INDEX_MAP = {
    ci_runners: [
      {
        old_name: :idx_ci_runners_e59bb2812d_on_contacted_at_and_id_where_inactive,
        new_name: :index_ci_runners_on_contacted_at_and_id_where_inactive
      },
      {
        old_name: :idx_ci_runners_e59bb2812d_on_token_expires_at_desc_and_id_desc,
        new_name: :index_ci_runners_on_token_expires_at_desc_and_id_desc
      },
      {
        old_name: :idx_uniq_ci_runners_e59bb2812d_on_token_and_type_where_not_null,
        new_name: :index_uniq_ci_runners_on_token_and_runner_type
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_active_and_id,
        new_name: :index_ci_runners_on_active
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_contacted_at_and_id_desc,
        new_name: :index_ci_runners_on_contacted_at_and_id_desc
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_contacted_at_desc_and_id_desc,
        new_name: :index_ci_runners_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_created_at_and_id_desc,
        new_name: :index_ci_runners_on_created_at_and_id_desc
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_created_at_and_id_where_inactive,
        new_name: :index_ci_runners_on_created_at_and_id_where_inactive
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_created_at_desc_and_id_desc,
        new_name: :index_ci_runners_on_created_at_desc_and_id_desc
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_creator_id_where_not_null,
        new_name: :index_ci_runners_on_creator_id_where_creator_id_not_null
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_description_trigram,
        new_name: :index_ci_runners_on_description_trigram
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_locked,
        new_name: :index_ci_runners_on_locked
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_sharding_key_id_where_not_null,
        new_name: :index_ci_runners_on_sharding_key_id_when_not_null
      },
      {
        old_name: :index_ci_runners_e59bb2812d_on_token_expires_at_and_id_desc,
        new_name: :index_ci_runners_on_token_expires_at_and_id_desc
      },
      {
        old_name: :index_uniq_ci_runners_e59bb2812d_on_token_encrypted_and_type,
        new_name: :index_uniq_ci_runners_on_token_encrypted_and_runner_type
      }
    ],
    instance_type_ci_runners: [
      {
        old_name: :instance_type_ci_runners_e59bb2812d_active_id_idx,
        new_name: :index_instance_ci_runners_on_active
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_contacted_at_id_idx,
        new_name: :index_instance_ci_runners_on_contacted_at_and_id_desc
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_contacted_at_id_idx1,
        new_name: :index_instance_ci_runners_on_contacted_at_and_id_where_inactive
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_contacted_at_id_idx2,
        new_name: :index_instance_ci_runners_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_created_at_id_idx,
        new_name: :index_instance_ci_runners_on_created_at_and_id_desc
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_created_at_id_idx1,
        new_name: :index_instance_ci_runners_on_created_at_and_id_where_inactive
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_created_at_id_idx2,
        new_name: :index_instance_ci_runners_on_created_at_desc_and_id_desc
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_creator_id_idx,
        new_name: :idx_instance_ci_runners_on_creator_id_where_creator_id_not_null
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_sharding_key_id_idx,
        new_name: :index_instance_ci_runners_on_sharding_key_id_when_not_null
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_token_expires_at_id_idx,
        new_name: :index_instance_ci_runners_on_token_expires_at_and_id_desc
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_token_expires_at_id_idx1,
        new_name: :index_instance_ci_runners_on_token_expires_at_desc_and_id_desc
      },
      {
        old_name: :instance_type_ci_runners_e59bb2812d_token_runner_type_idx,
        new_name: :index_uniq_instance_ci_runners_on_token
      },
      {
        old_name: :instance_type_ci_runners_e59bb2_token_encrypted_runner_type_idx,
        new_name: :index_uniq_instance_ci_runners_on_token_encrypted
      }
    ],
    group_type_ci_runners: [
      {
        old_name: :group_type_ci_runners_e59bb2812_token_encrypted_runner_type_idx,
        new_name: :index_uniq_group_ci_runners_on_token_encrypted
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_token_runner_type_idx,
        new_name: :index_group_ci_runners_on_runner_type_and_id
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_active_id_idx,
        new_name: :index_group_ci_runners_on_active
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_contacted_at_id_idx,
        new_name: :index_group_ci_runners_on_contacted_at_and_id_desc
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_contacted_at_id_idx1,
        new_name: :index_group_ci_runners_on_contacted_at_and_id_where_inactive
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_contacted_at_id_idx2,
        new_name: :index_group_ci_runners_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_created_at_id_idx,
        new_name: :index_group_ci_runners_on_created_at_and_id_desc
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_created_at_id_idx1,
        new_name: :index_group_ci_runners_on_created_at_and_id_where_inactive
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_created_at_id_idx2,
        new_name: :index_group_ci_runners_on_created_at_desc_and_id_desc
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_creator_id_idx,
        new_name: :index_group_ci_runners_on_creator_id_where_creator_id_not_null
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_description_idx,
        new_name: :index_group_ci_runners_on_description_trigram
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_locked_idx,
        new_name: :index_group_ci_runners_on_locked
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_sharding_key_id_idx,
        new_name: :index_group_ci_runners_on_sharding_key_id_when_not_null
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_token_expires_at_id_idx,
        new_name: :index_group_ci_runners_on_token_expires_at_and_id_desc
      },
      {
        old_name: :group_type_ci_runners_e59bb2812d_token_expires_at_id_idx1,
        new_name: :index_group_ci_runners_on_token_expires_at_desc_and_id_desc
      }
    ],
    project_type_ci_runners: [
      {
        old_name: :project_type_ci_runners_e59bb2812d_token_runner_type_idx,
        new_name: :index_project_ci_runners_on_runner_type_and_id
      },
      {
        old_name: :project_type_ci_runners_e59bb28_token_encrypted_runner_type_idx,
        new_name: :index_uniq_project_ci_runners_on_token_encrypted_and_type
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_active_id_idx,
        new_name: :index_project_ci_runners_on_active
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_contacted_at_id_idx,
        new_name: :index_project_ci_runners_on_contacted_at_and_id_desc
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_contacted_at_id_idx1,
        new_name: :index_project_ci_runners_on_contacted_at_and_id_where_inactive
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_contacted_at_id_idx2,
        new_name: :index_project_ci_runners_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_created_at_id_idx,
        new_name: :index_project_ci_runners_on_created_at_and_id_desc
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_created_at_id_idx1,
        new_name: :index_project_ci_runners_on_created_at_and_id_where_inactive
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_created_at_id_idx2,
        new_name: :index_project_ci_runners_on_created_at_desc_and_id_desc
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_creator_id_idx,
        new_name: :idx_project_ci_runners_on_creator_id_where_creator_id_not_null
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_description_idx,
        new_name: :index_project_ci_runners_on_description_trigram
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_locked_idx,
        new_name: :index_project_ci_runners_on_locked
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_sharding_key_id_idx,
        new_name: :index_project_ci_runners_on_sharding_key_id_when_not_null
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_token_expires_at_id_idx,
        new_name: :index_project_ci_runners_on_token_expires_at_and_id_desc
      },
      {
        old_name: :project_type_ci_runners_e59bb2812d_token_expires_at_id_idx1,
        new_name: :index_project_ci_runners_on_token_expires_at_desc_and_id_desc
      }
    ],
    ci_runner_machines: [
      {
        old_name: :idx_ci_runner_machines_687967fa8a_on_contacted_at_desc_id_desc,
        new_name: :index_ci_runner_machines_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :idx_ci_runner_machines_687967fa8a_on_sharding_key_where_notnull,
        new_name: :index_ci_runner_machines_on_sharding_key_id_when_not_null
      },
      {
        old_name: :idx_uniq_ci_runner_machines_687967fa8a_on_runner_id_system_xid,
        new_name: :index_ci_runner_machines_on_runner_id_and_type_and_system_xid
      },
      {
        old_name: :index_ci_runner_machines_687967fa8a_on_created_at_and_id_desc,
        new_name: :index_ci_runner_machines_on_created_at_and_id_desc
      },
      {
        old_name: :index_ci_runner_machines_687967fa8a_on_major_version,
        new_name: :index_ci_runner_machines_on_major_version_trigram
      },
      {
        old_name: :index_ci_runner_machines_687967fa8a_on_minor_version,
        new_name: :index_ci_runner_machines_on_minor_version_trigram
      },
      {
        old_name: :index_ci_runner_machines_687967fa8a_on_patch_version,
        new_name: :index_ci_runner_machines_on_patch_version_trigram
      },
      {
        old_name: :index_ci_runner_machines_687967fa8a_on_version,
        new_name: :index_ci_runner_machines_on_version
      }
    ],
    instance_type_ci_runner_machines: [
      {
        old_name: :instance_type_ci_runner_machi_runner_id_runner_type_system__idx,
        new_name: :index_instance_ci_runner_machines_on_runner_id_and_system_xid
      },
      {
        old_name: :instance_type_ci_runner_machin_substring_version_runner_id_idx1,
        new_name: :index_instance_ci_runner_machines_on_minor_version_trigram
      },
      {
        old_name: :instance_type_ci_runner_machin_substring_version_runner_id_idx2,
        new_name: :index_instance_ci_runner_machines_on_patch_version_trigram
      },
      {
        old_name: :instance_type_ci_runner_machine_substring_version_runner_id_idx,
        new_name: :index_instance_ci_runner_machines_on_major_version_trigram
      },
      {
        old_name: :instance_type_ci_runner_machines_687967fa8a_contacted_at_id_idx,
        new_name: :idx_instance_ci_runner_machines_on_contacted_at_desc_id_desc
      },
      {
        old_name: :instance_type_ci_runner_machines_687967fa8a_created_at_id_idx,
        new_name: :index_instance_ci_runner_machines_on_created_at_and_id_desc
      },
      {
        old_name: :instance_type_ci_runner_machines_687967fa8a_sharding_key_id_idx,
        new_name: :idx_instance_ci_runner_machines_on_sharding_key_when_not_null
      },
      {
        old_name: :instance_type_ci_runner_machines_687967fa8a_version_idx,
        new_name: :index_instance_ci_runner_machines_on_version
      }
    ],
    group_type_ci_runner_machines: [
      {
        old_name: :group_type_ci_runner_machines_687967fa8a_contacted_at_id_idx,
        new_name: :index_group_ci_runner_machines_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :group_type_ci_runner_machines_687967fa8a_created_at_id_idx,
        new_name: :index_group_ci_runner_machines_on_created_at_and_id_desc
      },
      {
        old_name: :group_type_ci_runner_machines_687967fa8a_sharding_key_id_idx,
        new_name: :index_group_ci_runner_machines_on_sharding_key_id_when_not_null
      },
      {
        old_name: :group_type_ci_runner_machines_687967fa8a_version_idx,
        new_name: :index_group_ci_runner_machines_on_version
      },
      {
        old_name: :group_type_ci_runner_machines_6_substring_version_runner_id_idx,
        new_name: :index_group_ci_runner_machines_on_major_version_trigram
      },
      {
        old_name: :group_type_ci_runner_machines__substring_version_runner_id_idx1,
        new_name: :index_group_ci_runner_machines_on_minor_version_trigram
      },
      {
        old_name: :group_type_ci_runner_machines__substring_version_runner_id_idx2,
        new_name: :index_group_ci_runner_machines_on_patch_version_trigram
      },
      {
        old_name: :group_type_ci_runner_machines_runner_id_runner_type_system__idx,
        new_name: :index_group_ci_runner_machines_on_runner_id_type_and_system_xid
      }
    ],
    project_type_ci_runner_machines: [
      {
        old_name: :project_type_ci_runner_machin_runner_id_runner_type_system__idx,
        new_name: :idx_project_ci_runner_machines_on_runner_id_type_and_system_xid
      },
      {
        old_name: :project_type_ci_runner_machine_substring_version_runner_id_idx1,
        new_name: :index_project_ci_runner_machines_on_minor_version_trigram
      },
      {
        old_name: :project_type_ci_runner_machine_substring_version_runner_id_idx2,
        new_name: :index_project_ci_runner_machines_on_patch_version_trigram
      },
      {
        old_name: :project_type_ci_runner_machines_687967fa8a_contacted_at_id_idx,
        new_name: :idx_project_ci_runner_machines_on_contacted_at_desc_and_id_desc
      },
      {
        old_name: :project_type_ci_runner_machines_687967fa8a_created_at_id_idx,
        new_name: :index_project_ci_runner_machines_on_created_at_and_id_desc
      },
      {
        old_name: :project_type_ci_runner_machines_687967fa8a_sharding_key_id_idx,
        new_name: :idx_project_ci_runner_machines_on_sharding_key_id_when_not_null
      },
      {
        old_name: :project_type_ci_runner_machines_687967fa8a_version_idx,
        new_name: :index_project_ci_runner_machines_on_version
      },
      {
        old_name: :project_type_ci_runner_machines_substring_version_runner_id_idx,
        new_name: :index_project_ci_runner_machines_on_major_version_trigram
      }
    ]
  }

  def up
    each_renamed_table do |table_name, archived_table_name, renamed_index|
      next unless index_name_exists?(table_name, renamed_index[:old_name])

      archived_idx_name = "#{renamed_index[:new_name]}_"

      with_lock_retries(raise_on_exhaustion: true) do
        if index_name_exists?(archived_table_name, renamed_index[:new_name])
          # Avoid clashing with the archived index name, by renaming the archived index name
          rename_index(archived_table_name, renamed_index[:new_name], archived_idx_name)
        end

        rename_index(table_name, renamed_index[:old_name], renamed_index[:new_name])
      end
    end
  end

  def down
    each_renamed_table do |table_name, archived_table_name, renamed_index|
      next unless index_name_exists?(table_name, renamed_index[:new_name])

      archived_idx_name = "#{renamed_index[:new_name]}_"

      with_lock_retries(raise_on_exhaustion: true) do
        rename_index(table_name, renamed_index[:new_name], renamed_index[:old_name])

        if index_name_exists?(archived_table_name, archived_idx_name)
          # Rename the archived index name back to the original
          rename_index(archived_table_name, archived_idx_name, archived_idx_name.delete_suffix('_'))
        end
      end
    end
  end

  private

  def each_renamed_table
    RENAMED_TABLES_INDEX_MAP.each do |table_name, renamed_indexes|
      archived_table_name = "#{table_name}_archived"

      renamed_indexes.each do |renamed_index|
        yield table_name, archived_table_name, renamed_index
      end
    end
  end
end
