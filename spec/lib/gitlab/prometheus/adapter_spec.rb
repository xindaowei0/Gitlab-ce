# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Prometheus::Adapter do
  let_it_be(:project) { create(:project) }
  let_it_be(:cluster, reload: true) { create(:cluster, :provided_by_user, environment_scope: '*', projects: [project]) }

  subject { described_class.new(project, cluster) }

  describe '#prometheus_adapter' do
    context 'prometheus integration can execute queries' do
      let!(:prometheus) { create(:clusters_integrations_prometheus, cluster: cluster, enabled: false) }

      it 'return prometheus integration as prometheus adapter' do
        expect(subject.prometheus_adapter).to be_nil
      end

      context 'with cluster with prometheus available' do
        let!(:prometheus) { create(:clusters_integrations_prometheus, cluster: cluster) }

        it 'returns prometheus integration' do
          expect(subject.prometheus_adapter).to be_a(Clusters::Integrations::Prometheus)
        end
      end
    end
  end
end
