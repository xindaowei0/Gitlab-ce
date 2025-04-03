# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Profiles > Usage Quotas > Storage tab', :js, feature_category: :consumables_cost_management do
  let_it_be(:namespace_storage_size_used) { 12.megabytes }
  let_it_be(:user, reload: true) { create(:user, :with_namespace) }
  let_it_be(:root_storage_statistics, refind: true) do
    create(:namespace_root_storage_statistics, namespace: user.namespace, storage_size: namespace_storage_size_used)
  end

  before do
    # Disable the logic that reaches out to CDot
    stub_feature_flags(limited_access_modal: false)
    stub_application_setting(check_namespace_plan: false)
    sign_in(user)
  end

  it_behaves_like 'namespace Usage Quotas > Storage tab' do
    let_it_be(:namespace_storage_size_used_text) { '12.0 MiB' }
    let_it_be(:storage_tab_url) { profile_usage_quotas_path(anchor: 'storage-quota-tab') }
    let_it_be(:other_tab_url) { profile_usage_quotas_path(anchor: 'import-usage-tab') }
  end
end
