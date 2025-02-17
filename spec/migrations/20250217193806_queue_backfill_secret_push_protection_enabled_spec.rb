# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe QueueBackfillSecretPushProtectionEnabled, migration: :gitlab_?, feature_category: :secret_detection do
  let(:migration) { described_class.new }
  let(:batched_migration) { table(:batched_background_migrations) }

  it 'schedules the batched background migration' do
    migration.up

    expect(batched_migration.where(job_class_name: 'BackfillSecretPushProtectionEnabled')).to exist
  end

  it 'removes the batched background migration on down' do
    migration.up
    migration.down

    expect(batched_migration.where(job_class_name: 'BackfillSecretPushProtectionEnabled')).not_to exist
  end
end
