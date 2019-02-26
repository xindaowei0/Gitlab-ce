# frozen_string_literal: true

class RerunEncryptRunnersTokens < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  # This is ALMOST exact copy of db/post_migrate/20181121111200_schedule_runners_token_encryption.rb
  # to re-run the previous migration before `stealing` it

  DOWNTIME = false
  BATCH_SIZE = 10000
  RANGE_SIZE = 2000
  MIGRATION = 'EncryptRunnersTokens'

  MODELS = [
    ::Gitlab::BackgroundMigration::Models::EncryptColumns::Settings,
    ::Gitlab::BackgroundMigration::Models::EncryptColumns::Namespace,
    ::Gitlab::BackgroundMigration::Models::EncryptColumns::Project,
    ::Gitlab::BackgroundMigration::Models::EncryptColumns::Runner
  ].freeze

  disable_ddl_transaction!

  def up
    MODELS.each do |model|
      model.each_batch(of: BATCH_SIZE) do |relation, index|
        delay = index * 4.minutes

        # get batches that do not have ciphertext already set
        # this is done using the greedy search,
        # as we run on set of 10k rows only
        model.encrypted_attributes.each do |key, options|
          relation = relation.where.not(options[:attribute] => nil)
        end

        relation.each_batch(of: RANGE_SIZE) do |relation|
          range = relation.pluck('MIN(id)', 'MAX(id)').first
          args = [model.name.demodulize.downcase, *range]

          BackgroundMigrationWorker.perform_in(delay, MIGRATION, args)
        end
      end
    end
  end

  def down
    # no-op
  end
end
