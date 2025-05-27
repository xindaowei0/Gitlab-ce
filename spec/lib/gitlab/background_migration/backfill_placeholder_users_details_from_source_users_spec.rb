# frozen_string_literal: true

require 'spec_helper'
RSpec.describe Gitlab::BackgroundMigration::BackfillPlaceholderUsersDetailsFromSourceUsers, feature_category: :importers do
  let(:migration_attrs) do
    {
      start_id: import_source_users_table.minimum(:id),
      end_id: import_source_users_table.maximum(:id),
      batch_table: :import_source_users,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: connection
    }
  end

  let(:migration) { described_class.new(**migration_attrs) }
  let(:connection) { ApplicationRecord.connection }

  let(:import_source_users_table) { table(:import_source_users) }
  let(:import_placeholder_user_details_table) { table(:import_placeholder_user_details) }
  let(:users_table) { table(:users) }
  let(:namespaces_table) { table(:namespaces) }
  let(:organizations_table) { table(:organizations) }

  let(:organization) { create_organization }
  let(:namespace) { create_namespace(organization_id: organization.id) }
  let(:user) { create_user(email: "test1@example.com", username: "test1") }

  let(:source_user_with_placeholder) { create_source_user(placeholder_user_id: user.id, namespace_id: namespace.id) }
  let(:source_user_without_placeholder) { create_source_user(placeholder_user_id: nil, namespace_id: namespace.id) }
  let(:existing_user) { create_user(email: "test2@example.com", username: "test2") }
  let(:source_user_with_existing_detail) do
    create_source_user(placeholder_user_id: existing_user.id, namespace_id: namespace.id)
  end

  let!(:existing_detail) do
    create_placeholder_user_detail(placeholder_user_id: existing_user.id, namespace_id: namespace.id,
      organization_id: organization.id)
  end

  describe '#perform' do
    it 'creates placeholder user details for source users without them' do
      create_source_user(placeholder_user_id: user.id, namespace_id: namespace.id)

      expect do
        migration.perform
      end.to change { count_placeholder_user_details }.by(1)

      expect(placeholder_user_detail_exists?(user.id)).to be true

      detail = find_placeholder_user_detail(user.id)
      expect(detail['namespace_id']).to eq(namespace.id)
      expect(detail['organization_id']).to eq(organization.id)
    end

    it 'skips source users without placeholder_user_id' do
      create_source_user(placeholder_user_id: nil, namespace_id: namespace.id)

      expect do
        migration.perform
      end.not_to change { count_placeholder_user_details }
    end

    it 'skips source users that already have placeholder user details' do
      create_source_user(placeholder_user_id: existing_user.id, namespace_id: namespace.id)

      expect do
        migration.perform
      end.not_to change { count_placeholder_user_details(existing_user.id) }
    end
  end

  def create_organization
    organizations_table.create!(
      name: 'GitLab Enterprise',
      path: 'gitlab-enterprise'
    )
  end

  def create_namespace(organization_id:)
    namespaces_table.create!(
      name: 'Engineering Department',
      path: 'engineering-dept',
      organization_id: organization_id
    )
  end

  def create_user(overrides = {})
    attrs = {
      email: "test@example.com",
      notification_email: "test@example.com",
      name: "test",
      username: "test",
      state: "active",
      projects_limit: 10
    }.merge(overrides)

    users_table.create!(attrs)
  end

  def create_source_user(placeholder_user_id:, namespace_id:)
    import_source_users_table.create!(
      placeholder_user_id: placeholder_user_id,
      namespace_id: namespace_id,
      source_user_identifier: SecureRandom.uuid,
      source_hostname: 'https://gitlab.com',
      source_name: 'test-user',
      source_username: 'test-user1',
      import_type: 'gitlab_migration'
    )
  end

  def create_placeholder_user_detail(placeholder_user_id:, namespace_id:, organization_id:)
    import_placeholder_user_details_table.create!(
      placeholder_user_id: placeholder_user_id,
      namespace_id: namespace_id,
      organization_id: organization_id
    )
  end

  def count_placeholder_user_details(placeholder_user_id = nil)
    where_clause = placeholder_user_id.nil? ? '' : "WHERE placeholder_user_id = #{placeholder_user_id}"
    query = <<~SQL
      SELECT COUNT(*) FROM import_placeholder_user_details #{where_clause}
    SQL
    connection.execute(query).first['count'].to_i
  end

  def placeholder_user_detail_exists?(placeholder_user_id)
    connection.execute(<<~SQL).any?
      SELECT 1 FROM import_placeholder_user_details WHERE placeholder_user_id = #{placeholder_user_id} LIMIT 1
    SQL
  end

  def find_placeholder_user_detail(placeholder_user_id)
    connection.execute(<<~SQL).first
      SELECT * FROM import_placeholder_user_details WHERE placeholder_user_id = #{placeholder_user_id} LIMIT 1
    SQL
  end
end
