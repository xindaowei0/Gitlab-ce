# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::DeduplicateProjectAuthorizations, :migration_with_transaction, feature_category: :user_management do
  let(:connection) { ApplicationRecord.connection }

  let(:authorizations) { table(:project_authorizations) }
  let(:users) { table(:users) }
  let(:organizations) { table(:organizations) }
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }

  let!(:organization) do
    organizations.create!(name: 'org', path: 'org', visibility_level: Gitlab::VisibilityLevel::PRIVATE)
  end

  let!(:user1) { users.create!(name: 'user1', email: 'user1@example.com', projects_limit: 0) }
  let!(:user2) { users.create!(name: 'user2', email: 'user2@example.com', projects_limit: 0) }
  let!(:namespace1) { namespaces.create!(name: '1', path: '1', organization_id: organization.id) }
  let!(:namespace2) { namespaces.create!(name: '2', path: '2', organization_id: organization.id) }

  let!(:project1) do
    projects.create!(namespace_id: namespace1.id, project_namespace_id: namespace1.id, organization_id: organization.id)
  end

  let!(:project2) do
    projects.create!(namespace_id: namespace2.id, project_namespace_id: namespace2.id, organization_id: organization.id)
  end

  let(:migration) do
    described_class.new(
      start_cursor: [user1.id, project1.id, Gitlab::Access::DEVELOPER],
      end_cursor: [user2.id, project2.id, Gitlab::Access::DEVELOPER],
      batch_table: :project_authorizations,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: connection)
  end

  subject(:perform) { migration.perform }

  context 'with user with multiple projects' do
    before do
      authorizations.create!(
        project_id: project1.id,
        user_id: user1.id,
        access_level: Gitlab::Access::DEVELOPER)

      authorizations.create!(
        project_id: project2.id,
        user_id: user1.id,
        access_level: Gitlab::Access::DEVELOPER)
    end

    it { expect { perform }.not_to change { ProjectAuthorization.count } }
  end

  context 'with project with multiple users' do
    before do
      authorizations.create!(
        project_id: project1.id,
        user_id: user1.id,
        access_level: Gitlab::Access::DEVELOPER)

      authorizations.create!(
        project_id: project1.id,
        user_id: user2.id,
        access_level: Gitlab::Access::DEVELOPER)
    end

    it { expect { perform }.not_to change { ProjectAuthorization.count } }
  end

  context 'with same project and user but different access level' do
    before do
      authorizations.create!(
        project_id: project1.id,
        user_id: user1.id,
        access_level: Gitlab::Access::DEVELOPER)

      authorizations.create!(
        project_id: project1.id,
        user_id: user1.id,
        access_level: Gitlab::Access::MAINTAINER)

      authorizations.create!(
        project_id: project1.id,
        user_id: user1.id,
        access_level: Gitlab::Access::REPORTER)
    end

    it { expect { perform }.to change { ProjectAuthorization.count }.from(3).to(1) }

    it 'retains the lowest access level' do
      perform

      all_records = ProjectAuthorization.all.to_a
      expect(all_records.count).to be(1)
      expect(all_records.first.access_level).to eq(Gitlab::Access::REPORTER)
    end
  end
end
