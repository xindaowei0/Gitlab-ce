# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WebHook, feature_category: :webhooks do
  it_behaves_like 'a webhook', factory: :project_hook

  describe 'associations' do
    it { is_expected.to have_many(:web_hook_logs) }
  end

  describe '#destroy' do
    it 'does not cascade to web_hook_logs' do
      web_hook = create(:project_hook)
      create_list(:web_hook_log, 3, web_hook: web_hook)

      expect { web_hook.destroy! }.not_to change { web_hook.web_hook_logs.count }
    end
  end
end
