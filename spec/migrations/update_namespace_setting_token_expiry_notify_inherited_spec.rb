# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe UpdateNamespaceSettingTokenExpiryNotifyInherited, migration: :gitlab_main, feature_category: :system_access do
  let(:migration) { described_class.new }

  let(:namespaces_table) { table(:namespaces) }
  let(:namespace) { namespaces_table.create!(name: 'something', path: generate(:username)) }
  let(:namespace_settings_table) { table(:namespace_settings) }
  let(:namespace_setting) do
    namespace_settings_table.create!(
      namespace_id: namespace.id,
      token_expiry_notify_inherited: true
    )
  end

  describe '#up' do
    context 'when ghost user exists' do
      it 'migrates the setting to nil' do
        expect { migrate! }
          .to change { namespace_setting.reload.token_expiry_notify_inherited }
          .from(true).to(nil)
      end
    end
  end
end
