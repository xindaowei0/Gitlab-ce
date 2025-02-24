# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe QueueDeduplicateProjectAuthorizations, migration: :gitlab_main, feature_category: :user_management do
  let!(:batched_migration) { described_class::MIGRATION }

  context 'on GitLab.com' do
    before do
      allow(Gitlab).to receive(:com_except_jh?).and_return(true)
    end

    it 'does not schedule a new batched migration' do
      reversible_migration do |migration|
        migration.before -> {
          expect(batched_migration).not_to have_scheduled_batched_migration
        }

        migration.after -> {
          expect(batched_migration).not_to have_scheduled_batched_migration
        }
      end
    end
  end

  context 'when self-managed' do
    before do
      allow(Gitlab).to receive(:com_except_jh?).and_return(false)
    end

    context 'without rows in project_authorizations' do
      it 'does not schedule a new batched migration' do
        reversible_migration do |migration|
          migration.before -> {
            expect(batched_migration).not_to have_scheduled_batched_migration
          }

          migration.after -> {
            expect(batched_migration).not_to have_scheduled_batched_migration
          }
        end
      end
    end

    context 'with rows in project_authorizations' do
      let(:authorizations) { table(:project_authorizations) }
      let(:users) { table(:users) }
      let(:organizations) { table(:organizations) }
      let(:namespaces) { table(:namespaces) }
      let(:projects) { table(:projects) }

      let!(:organization) do
        organizations.create!(name: 'org', path: 'org', visibility_level: Gitlab::VisibilityLevel::PRIVATE)
      end

      let!(:user) { users.create!(name: 'user1', email: 'user1@example.com', projects_limit: 0) }
      let!(:namespace) { namespaces.create!(name: '1', path: '1', organization_id: organization.id) }
      let!(:project) do
        projects.create!(namespace_id: namespace.id, project_namespace_id: namespace.id,
          organization_id: organization.id)
      end

      before do
        authorizations.create!(
          project_id: project.id,
          user_id: user.id,
          access_level: Gitlab::Access::DEVELOPER)
      end

      it 'schedules a new batched migration' do
        reversible_migration do |migration|
          migration.before -> {
            expect(batched_migration).not_to have_scheduled_batched_migration
          }

          migration.after -> {
            expect(batched_migration).to have_scheduled_batched_migration(
              table_name: described_class::TABLE_NAME.to_sym,
              column_name: :id,
              interval: described_class::DELAY_INTERVAL,
              batch_size: described_class::BATCH_SIZE,
              sub_batch_size: described_class::SUB_BATCH_SIZE
            )
          }
        end
      end
    end
  end
end
