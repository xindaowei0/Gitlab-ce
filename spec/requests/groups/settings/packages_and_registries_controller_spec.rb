# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::Settings::PackagesAndRegistriesController, feature_category: :package_registry do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }

  describe 'GET #show' do
    subject { get group_settings_packages_and_registries_path(group) }

    context 'when user is unauthorized' do
      before do
        sign_in(user)
      end

      it_behaves_like 'returning response status', :not_found
    end

    context 'when user is authorized' do
      before_all do
        group.add_owner(user)
      end

      before do
        sign_in(user)
        stub_config(packages: { enabled: true })
      end

      it_behaves_like 'returning response status', :ok

      it_behaves_like 'pushed feature flag', :maven_central_request_forwarding
      it_behaves_like 'pushed feature flag', :dependency_proxy_containers_docker_hub_credentials

      context 'when packages feature is disabled' do
        before do
          stub_config(packages: { enabled: false })
        end

        it_behaves_like 'returning response status', :not_found
      end
    end
  end
end
