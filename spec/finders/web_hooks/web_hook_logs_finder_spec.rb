# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WebHooks::WebHookLogsFinder, feature_category: :webhooks do
  let_it_be(:user) { create(:user) }
  let_it_be_with_reload(:group) { create(:group) }
  let_it_be(:project) { create(:project, :repository, namespace: group) }
  let(:web_hook) { create(:project_hook, project: project) }

  it_behaves_like described_class, ProjectHook
end
