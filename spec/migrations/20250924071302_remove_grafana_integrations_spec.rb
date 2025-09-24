# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe RemoveGrafanaIntegrations, feature_category: :observability do
  include Database::TableSchemaHelpers

  let(:table_name) { :grafana_integrations }
  let(:column_attributes) do
    [
      { name: 'id', sql_type: 'bigint', null: false, default: nil },
      { name: 'project_id', sql_type: 'bigint', null: false, default: nil },
      { name: 'created_at', sql_type: 'timestamp with time zone', null: false, default: nil },
      { name: 'updated_at', sql_type: 'timestamp with time zone', null: false, default: nil },
      { name: 'encrypted_token', sql_type: 'character varying(255)', null: false, default: nil },
      { name: 'encrypted_token_iv', sql_type: 'character varying(255)', null: false, default: nil },
      { name: 'grafana_url', sql_type: 'character varying(1024)', null: false, default: nil },
      { name: 'enabled', sql_type: 'boolean', null: false, default: 'false' }
    ]
  end

  it 'drops the grafana_integrations table' do
    reversible_migration do |migration|
      migration.before -> {
        expect_table_columns_to_match(column_attributes, table_name)
        expect_primary_keys_after_tables([table_name])
        expect_index_to_exist('index_grafana_integrations_on_enabled')
        expect_index_to_exist('index_grafana_integrations_on_project_id')
      }

      migration.after -> {
        expect(connection.table_exists?(table_name)).to be(false)
      }
    end
  end
end
