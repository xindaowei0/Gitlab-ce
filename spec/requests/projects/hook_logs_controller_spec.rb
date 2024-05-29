# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::HookLogsController, feature_category: :webhooks do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, namespace: create(:group)) }
  let_it_be_with_refind(:web_hook) { create(:project_hook, project: project) }
  let_it_be_with_refind(:web_hook_log) { create(:web_hook_log, web_hook: web_hook) }

  it_behaves_like WebHooks::HookLogActions do
    let(:edit_hook_path) { edit_project_hook_url(project, web_hook) }

    before_all do
      project.add_owner(user)
    end
  end

  context 'with a custom role' do
    let_it_be(:role) { create(:member_role, :guest, :admin_web_hook) }
    let_it_be(:membership) { create(:group_member, :guest, member_role: role, user: user, group: project.group) }

    before do
      stub_licensed_features(custom_roles: true)
    end

    it_behaves_like WebHooks::HookLogActions do
      let(:edit_hook_path) { edit_project_hook_url(project, web_hook) }
    end
  end
end
