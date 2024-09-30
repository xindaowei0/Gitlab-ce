# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/background_migration/consistent_gitlab_schema'

RSpec.describe RuboCop::Cop::BackgroundMigration::ConsistentGitlabSchema, feature_category: :database do
  describe 'bad examples' do
    context 'when one of the specs does not specify a matching gitlab_schema' do
      it 'registers an offense' do
        expect_offense(<<~CODE)
          require_migration!

          RSpec.describe QueueBackfillDeploymentApprovalsProjectId, feature_category: :continuous_delivery do
            let!(:batched_migration) { described_class::MIGRATION }

            it 'schedules a new batched migration' do
              reversible_migration do |migration|
                migration.before -> {
                  expect(batched_migration).not_to have_scheduled_batched_migration
                                                   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Ensure consistent `:gitlab_schema` argument values in `have_scheduled_batched_migration` calls.

                }

                migration.after -> {
                  expect(batched_migration).to have_scheduled_batched_migration(
                    table_name: :deployment_approvals,
                    column_name: :id,
                    gitlab_schema: :gitlab_main_cell,
                    job_arguments: []
                  )
                }
              end
            end
          end
        CODE
      end
    end
  end

  describe 'good examples' do
    context 'when not specifying gitlab_schema' do
      it 'does not register an offense' do
        expect_no_offenses(<<~CODE)
          require_migration!

          RSpec.describe QueueBackfillDeploymentApprovalsProjectId, feature_category: :continuous_delivery do
            let!(:batched_migration) { described_class::MIGRATION }

            it 'schedules a new batched migration' do
              reversible_migration do |migration|
                migration.before -> {
                  expect(batched_migration).not_to have_scheduled_batched_migration
                }

                migration.after -> {
                  expect(batched_migration).to have_scheduled_batched_migration(
                    table_name: :deployment_approvals,
                    column_name: :id,
                    job_arguments: []
                  )
                }
              end
            end
          end
        CODE
      end
    end

    context 'when gitlab_schema is specified' do
      it 'does not register an offense' do
        expect_no_offenses(<<~CODE)
          require_migration!

          RSpec.describe QueueBackfillDeploymentApprovalsProjectId, migration: :gitlab_main_cell,
            feature_category: :continuous_delivery do
            let!(:batched_migration) { described_class::MIGRATION }

            it 'schedules a new batched migration' do
              reversible_migration do |migration|
                migration.before -> {
                  expect(batched_migration).not_to have_scheduled_batched_migration(gitlab_schema: :gitlab_main_cell)
                }

                migration.after -> {
                  expect(batched_migration).to have_scheduled_batched_migration(
                    table_name: :deployment_approvals,
                    column_name: :id,
                    gitlab_schema: :gitlab_main_cell,
                    job_arguments: []
                  )
                }
              end
            end
          end
        CODE
      end
    end
  end
end
