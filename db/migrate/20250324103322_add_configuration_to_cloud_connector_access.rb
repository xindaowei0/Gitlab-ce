# frozen_string_literal: true

class AddConfigurationToCloudConnectorAccess < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    add_column :cloud_connector_access, :configuration, :jsonb
  end
end
