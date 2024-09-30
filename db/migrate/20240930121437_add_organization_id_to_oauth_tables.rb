# frozen_string_literal: true

class AddOrganizationIdToOauthTables < Gitlab::Database::Migration[2.2]
  DEFAULT_ORGANIZATION_ID = 1

  disable_ddl_transaction!
  milestone '17.5'

  def change
    [:oauth_access_grants, :oauth_access_tokens, :oauth_openid_requests].each do |table|
      add_column table, :organization_id, :bigint,
        default: DEFAULT_ORGANIZATION_ID,
        null: false,
        if_not_exists: true
    end
  end
end
