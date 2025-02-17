# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillSecretPushProtectionEnabled, feature_category: :secret_detection do
  let(:migration) { described_class.new }
  let(:project_security_settings) { table(:project_security_settings) }

  before do
    project_security_settings.create!(project_id: 1, pre_receive_secret_detection_enabled: true,
      secret_push_protection_enabled: nil)
    project_security_settings.create!(project_id: 2, pre_receive_secret_detection_enabled: false,
      secret_push_protection_enabled: nil)
    project_security_settings.create!(project_id: 3, pre_receive_secret_detection_enabled: false,
      secret_push_protection_enabled: false)
    project_security_settings.create!(project_id: 4, pre_receive_secret_detection_enabled: true,
      secret_push_protection_enabled: false)
  end

  it 'updates the rows where secret_push_protection_enabled is NULL' do
    migration.perform(1, 4)

    expect(project_security_settings.where(project_id: 1).pluck(:secret_push_protection_enabled)).to eq([true])
    expect(project_security_settings.where(project_id: 2).pluck(:secret_push_protection_enabled)).to eq([false])
    expect(project_security_settings.where(project_id: 3).pluck(:secret_push_protection_enabled)).to eq([false])
    expect(project_security_settings.where(project_id: 4).pluck(:secret_push_protection_enabled)).to eq([false])
  end
end
