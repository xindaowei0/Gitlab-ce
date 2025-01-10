# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe SplitMicrosoftApplicationsData, migration: :gitlab_main, feature_category: :system_access do
  let(:migration) { described_class.new }

  let(:microsoft_applications) { table(:system_access_microsoft_applications) }
  let(:group_microsoft_applications) { table(:system_access_group_microsoft_applications) }

  let(:microsoft_graph_access_tokens) { table(:system_access_microsoft_graph_access_tokens) }
  let(:group_microsoft_graph_access_tokens) { table(:system_access_group_microsoft_graph_access_tokens) }

  let(:namespaces) { table(:namespaces) }
  let(:organizations) { table(:organizations) }

  let(:organization) do
    organizations.create!(
      name: 'test org',
      path: 'test_org'
    )
  end

  let(:group) do
    namespaces.create!(
      name: 'Microsoft App Group',
      path: 'microsoft_app_group',
      type: 'Group',
      description: 'Migration test group',
      organization_id: organization.id
    )
  end

  let(:group_2) do
    namespaces.create!(
      name: 'Microsoft App Group 2',
      path: 'microsoft_app_group_2',
      type: 'Group',
      description: 'Migration test group 2',
      organization_id: organization.id
    )
  end

  let(:instance_app) do
    microsoft_applications.create!(
      enabled: true,
      tenant_xid: 'abc123',
      client_xid: 'def456',
      encrypted_client_secret: 'ghi789',
      encrypted_client_secret_iv: 'ghi789'
    )
  end

  let(:instance_token) do
    microsoft_graph_access_tokens.create!(
      system_access_microsoft_application_id: instance_app.id,
      expires_in: 10.days,
      encrypted_token: 'abc123',
      encrypted_token_iv: 'def456'
    )
  end

  let(:group_app) do
    microsoft_applications.create!(
      namespace_id: group.id,
      enabled: true,
      tenant_xid: 'abc123',
      client_xid: 'def456',
      encrypted_client_secret: 'ghi789',
      encrypted_client_secret_iv: 'ghi789'
    )
  end

  let(:group_app_2) do
    microsoft_applications.create!(
      namespace_id: group_2.id,
      enabled: true,
      tenant_xid: 'abc123',
      client_xid: 'def456',
      encrypted_client_secret: 'ghi789',
      encrypted_client_secret_iv: 'ghi789'
    )
  end

  let(:group_token) do
    microsoft_graph_access_tokens.create!(
      system_access_microsoft_application_id: group_app.id,
      expires_in: 10.days,
      encrypted_token: 'abc123',
      encrypted_token_iv: 'def456'
    )
  end

  let(:group_token_2) do
    microsoft_graph_access_tokens.create!(
      system_access_microsoft_application_id: group_app_2.id,
      expires_in: 10.days,
      encrypted_token: 'abc123',
      encrypted_token_iv: 'def456'
    )
  end

  it 'migrates data to appropriate tables' do
    instance_app
    instance_token

    group
    group_app
    group_app_2
    group_token
    group_token_2

    migrate!

    expect(group_microsoft_applications.count).to eq(2)
    expect(group_microsoft_graph_access_tokens.count).to eq(2)

    group_app = group_microsoft_applications.first
    group_token = group_microsoft_graph_access_tokens.first
    expect(group_token.system_access_group_microsoft_application_id).to eq(group_app.id)

    group_app = group_microsoft_applications.last
    group_token = group_microsoft_graph_access_tokens.last
    expect(group_token.system_access_group_microsoft_application_id).to eq(group_app.id)
  end
end
