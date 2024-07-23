# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Entities::ExternalStatusCheck, feature_category: :settings do
  describe '#as_json' do
    subject { entity.as_json }

    let_it_be(:project) { create(:project, :public) }
    let_it_be(:status_check) { create(:external_status_check, project: project) }
    let(:entity) { described_class.new(status_check) }

    it 'includes fields from status_check entity' do
      expect(entity.as_json).to eq(
        id: status_check.id,
        name: status_check.name,
        project_id: status_check.project_id,
        external_url: status_check.external_url,
        protected_branches: status_check.protected_branches,
        shared_secret: status_check.shared_secret
      )
    end
  end
end
