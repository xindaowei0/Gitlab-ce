# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Pages::UpdateService, feature_category: :pages do
  let_it_be(:admin) { create(:admin) }
  let_it_be_with_reload(:project) { create(:project) }
  let(:service) { described_class.new(project, admin, params) }

  before do
    stub_pages_setting(external_https: true)
  end

  context 'when updating pages settings' do
    let(:params) do
      { pages_unique_domain_enabled: false, pages_https_only: false }
    end

    it 'updates pages_https_only setting' do
      expect { service.execute }
        .to change { project.reload.pages_https_only }.from(true).to(false)
    end

    it 'updates pages_unique_domain_enabled setting' do
      create(:project_setting, project: project, pages_unique_domain_enabled: true,
        pages_unique_domain: "random-unique-domain-here")

      expect { service.execute }
        .to change { project.reload.project_setting.pages_unique_domain_enabled }
        .from(true).to(false)
    end
  end
end
