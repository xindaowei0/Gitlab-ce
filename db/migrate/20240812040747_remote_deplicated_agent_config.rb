# frozen_string_literal: true

class RemoteDeplicatedAgentConfig < Gitlab::Database::Migration[2.2]
  milestone '17.3'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    all_records = RemoteDevelopment::RemoteDevelopmentAgentConfig.all.order(updated_at: :desc)

    ids_removing = []
    cluster_agent_id_set = Set.new

    all_records.each do |record|
      if cluster_agent_id_set.include?(record.cluster_agent_id)
        ids_removing << record.id
      else
        cluster_agent_id_set << record.cluster_agent_id
      end
    end

    Gitlab::AppLogger.warn(
      message: 'removing duplicated agent configs from migration',
      agent_config_ids_removing: ids_removing
    )

    RemoteDevelopment::RemoteDevelopmentAgentConfig.where(id: ids_removing).delete_all
    # sleep(1.minutes)
  end

  def down
    # removing duplicated agent config is irreversible
  end
end
