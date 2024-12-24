
# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CreateWorkloadService, :clean_gitlab_redis_cache, feature_category: :continuous_integration do
  include ProjectForksHelper
  include Ci::PipelineMessageHelpers

  let_it_be_with_refind(:project) { create(:project, :repository) }
  let_it_be_with_reload(:user) { project.first_owner }

  let(:service) { described_class.new(project, user) }

  describe '#execute' do
    let(:params) do
      {
        image: 'ubuntu',
        http_tunnel: {
          enabled: true,
          port: 3000
        },
        run_until_cancelled: true
      }
    end

    it 'creates a pipeline' do
      expect { service.execute(**params) }.to change { ::Ci::Pipeline.count }.by(1)
    end
  end
end
