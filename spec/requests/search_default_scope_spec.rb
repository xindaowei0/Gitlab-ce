# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Search with default scope setting', :clean_gitlab_redis_rate_limiting, feature_category: :global_search do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :public) }
  let_it_be(:group) { create(:group, :public) }
  let_it_be(:issue) { create(:issue, project: project, title: 'Test Issue') }
  let_it_be(:merge_request) { create(:merge_request, source_project: project, title: 'Test MR') }

  before do
    stub_feature_flags(search_scope_registry: true)
    sign_in(user)
  end

  shared_examples 'respects configured default scope' do |context_type|
    context "in #{context_type} search" do
      it 'uses configured default scope when no scope param is provided' do
        stub_application_setting(default_search_scope: 'issues')

        make_search_request(search: 'Test')

        expect(response).to have_gitlab_http_status(:ok)
        # The controller should use 'issues' as the default scope
        expect(assigns(:scope)).to eq('issues')
      end

      it 'respects explicit scope parameter over configured default' do
        stub_application_setting(default_search_scope: 'issues')

        make_search_request(search: 'Test', scope: 'merge_requests')

        expect(response).to have_gitlab_http_status(:ok)
        expect(assigns(:scope)).to eq('merge_requests')
      end

      it 'uses system default when setting is "system default"' do
        stub_application_setting(default_search_scope: 'system default')

        make_search_request(search: 'Test')

        expect(response).to have_gitlab_http_status(:ok)
        # Should use automatic default based on context
        expect(assigns(:scope)).to be_present
        expect(assigns(:scope)).not_to eq('system default')
      end

      it 'uses system default when setting is blank' do
        stub_application_setting(default_search_scope: '')

        make_search_request(search: 'Test')

        expect(response).to have_gitlab_http_status(:ok)
        # Should use automatic default based on context
        expect(assigns(:scope)).to be_present
      end
    end
  end

  describe 'global search' do
    def make_search_request(params)
      get search_path, params: params
    end

    include_examples 'respects configured default scope', 'global'

    it 'falls back to first available scope when configured default is not available' do
      stub_application_setting(default_search_scope: 'projects')

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('projects')
    end

    it 'falls back when configured default is disabled by settings' do
      stub_application_setting(
        default_search_scope: 'issues',
        global_search_issues_enabled: false
      )

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).not_to eq('issues')
      expect(assigns(:scope)).to eq('projects') # First available
    end

    context 'with different default scopes' do
      it 'uses issues as default when configured' do
        stub_application_setting(default_search_scope: 'issues')

        make_search_request(search: 'Test')

        expect(assigns(:scope)).to eq('issues')
      end

      it 'uses merge_requests as default when configured' do
        stub_application_setting(default_search_scope: 'merge_requests')

        make_search_request(search: 'Test')

        expect(assigns(:scope)).to eq('merge_requests')
      end

      it 'uses users as default when configured' do
        stub_application_setting(default_search_scope: 'users')

        make_search_request(search: 'Test')

        expect(assigns(:scope)).to eq('users')
      end
    end
  end

  describe 'project search' do
    def make_search_request(params)
      get search_path, params: params.merge(project_id: project.id)
    end

    include_examples 'respects configured default scope', 'project'

    it 'uses configured default when available in project context' do
      stub_application_setting(default_search_scope: 'issues')

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('issues')
    end

    it 'falls back when configured default is not available in project context' do
      stub_application_setting(default_search_scope: 'projects')

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      # 'projects' scope is not available in project context, should fall back
      expect(assigns(:scope)).not_to eq('projects')
      expect(assigns(:scope)).to be_present
    end

    it 'respects project-specific scope availability' do
      stub_application_setting(default_search_scope: 'blobs')

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      # 'blobs' is available in project context
      expect(assigns(:scope)).to eq('blobs')
    end
  end

  describe 'group search' do
    def make_search_request(params)
      get search_path, params: params.merge(group_id: group.id)
    end

    include_examples 'respects configured default scope', 'group'

    it 'uses configured default when available in group context' do
      stub_application_setting(default_search_scope: 'issues')

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('issues')
    end

    it 'falls back appropriately in group context' do
      stub_application_setting(default_search_scope: 'projects')

      make_search_request(search: 'Test')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('projects') # 'projects' is available in group context
    end
  end

  describe 'automatic code search routing removed' do
    def make_search_request(params)
      get search_path, params: params
    end

    it 'does not auto-redirect to blobs scope for searches with code literals' do
      stub_application_setting(default_search_scope: 'issues')

      # Search with code literal that would previously trigger auto-redirect
      make_search_request(search: 'blob:test.rb')

      expect(response).to have_gitlab_http_status(:ok)
      expect(response).not_to redirect_to(anything)
      # Should use configured default, not force 'blobs'
      expect(assigns(:scope)).to eq('issues')
    end

    it 'does not auto-redirect for extension: literal' do
      stub_application_setting(default_search_scope: 'merge_requests')

      make_search_request(search: 'extension:rb test')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('merge_requests')
    end

    it 'does not auto-redirect for path: literal' do
      stub_application_setting(default_search_scope: 'projects')

      make_search_request(search: 'path:app/models')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('projects')
    end

    it 'does not auto-redirect for filename: literal' do
      stub_application_setting(default_search_scope: 'users')

      make_search_request(search: 'filename:config.yml')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('users')
    end

    it 'still respects explicit blobs scope selection' do
      stub_application_setting(default_search_scope: 'issues')

      make_search_request(search: 'blob:test.rb', scope: 'blobs')

      expect(response).to have_gitlab_http_status(:ok)
      expect(assigns(:scope)).to eq('blobs')
    end
  end

  describe 'work_item_scope_frontend feature flag interaction' do
    def make_search_request(params)
      get search_path, params: params
    end

    context 'when work_item_scope_frontend is enabled' do
      before do
        stub_feature_flags(work_item_scope_frontend: user)
      end

      it 'falls back from issues scope when hidden by feature flag' do
        stub_application_setting(default_search_scope: 'issues')

        make_search_request(search: 'Test')

        expect(response).to have_gitlab_http_status(:ok)
        # 'issues' should be hidden, so should fall back
        expect(assigns(:scope)).not_to eq('issues')
        expect(assigns(:scope)).to eq('projects')
      end
    end

    context 'when work_item_scope_frontend is disabled' do
      before do
        stub_feature_flags(work_item_scope_frontend: false)
      end

      it 'uses issues scope when not hidden' do
        stub_application_setting(default_search_scope: 'issues')

        make_search_request(search: 'Test')

        expect(response).to have_gitlab_http_status(:ok)
        expect(assigns(:scope)).to eq('issues')
      end
    end
  end

  describe 'search_scope_registry feature flag' do
    def make_search_request(params)
      get search_path, params: params
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(search_scope_registry: false)
      end

      it 'falls back to legacy behavior' do
        stub_application_setting(default_search_scope: 'issues')

        make_search_request(search: 'Test')

        expect(response).to have_gitlab_http_status(:ok)
        # With feature flag off, should use legacy default ('projects')
        expect(assigns(:scope)).to eq('projects')
      end
    end
  end
end
