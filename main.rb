class Proxy
  # using id here, just because unique constraint is not in place, and we will find wrong record with cluster_agent_id
  def get(id, version)
    agent_config = ::RemoteDevelopment::RemoteDevelopmentAgentConfig.find(id)

    if version == agent_config.versions.size
      agent_config
    else
      agent_config.versions[version].reify
    end
  end
end

# create the agent_config new row
foo = RemoteDevelopment::RemoteDevelopmentAgentConfig.last.dup
foo.save!

# check status of versions
foo.versions
foo.versions.size # 1

workspace_1_agent_config_version = foo.versions.size # 1

# check behaviour
Proxy.new.get(foo.id, workspace_1_agent_config_version)

# update on foo again
foo.network_policy_enabled = false
foo.save!

# check status of versions
foo.versions
foo.versions.size # 2

workspace_2_agent_config_version = foo.versions.size # 2

# please note below 2 returns are different
Proxy.new.get(foo.id, workspace_2_agent_config_version)
# this is what you mentioned, latest version could not be retrieved from the version list
foo.versions[workspace_2_agent_config_version] # nil

# please note below 2 returns are the same, which means there is no version offset like we discussed
Proxy.new.get(foo.id, workspace_1_agent_config_version)
foo.versions[workspace_1_agent_config_version].reify
