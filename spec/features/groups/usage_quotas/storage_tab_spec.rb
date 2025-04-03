# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Groups > Usage Quotas > Storage tab', :js, feature_category: :consumables_cost_management do
  let_it_be(:namespace_storage_size_used) { 12.megabytes }
  let_it_be(:user, reload: true) { create(:user) }
  let_it_be(:group, reload: true) { create(:group) }
  let_it_be(:root_storage_statistics, refind: true) do
    create(:namespace_root_storage_statistics, namespace: group, storage_size: 12.megabytes)
  end

  before do
    # Disable the logic that reaches out to CDot
    stub_feature_flags(limited_access_modal: false)
    stub_application_setting(check_namespace_plan: false)
    group.add_owner(user)
    sign_in(user)
  end

  it_behaves_like 'namespace Usage Quotas > Storage tab' do
    let_it_be(:namespace_storage_size_used_text) { '12.0 MiB' }
    let(:storage_tab_url) { group_usage_quotas_path(group, anchor: 'storage-quota-tab') }
    let(:other_tab_url) { group_usage_quotas_path(group, anchor: 'import-usage-tab') }
  end
end
