# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::FanOutMigratePermanentlyDisabledWebhookIntoTemporarilyDisabled, feature_category: :integrations do
  let(:web_hooks) { table(:web_hooks) }

  let(:permanently_disabled_webhook) do
    web_hooks.create!(recent_failures: 2, disabled_until: Time.current + 1.minute)
  end

  let(:temporarily_disabled_webhook) { web_hooks.create!(recent_failures: 4, disabled_until: nil) }

  let(:migration_attrs) do
    {
      start_id: web_hooks.minimum(:id),
      end_id: web_hooks.maximum(:id),
      batch_table: :web_hooks,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    }
  end

  it 'migrates permanently disabled web hooks to temporarily disabled' do
    described_class.new(**migration_attrs).perform

    expect(web_hooks.where(disabled_until: nil).count).to eq(0)
  end
end
