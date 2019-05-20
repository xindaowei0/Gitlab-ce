require 'spec_helper'
require Rails.root.join('db', 'post_migrate', '20190517153211_migrate_k8s_service_integration.rb')

describe MigrateK8sServiceIntegration, :migration do
  context 'template service' do
    let!(:service) {
      MigrateK8sServiceIntegration::Service.create!(
        active: true,
        template: true,
        category: 'deployment',
        type: 'KubernetesService',
        properties: "{\"namespace\":\"prod\",\"api_url\":\"https://sample.kubernetes.com\",\"ca_pem\":\"ca_pem-sample\",\"token\":\"token-sample\"}"
      )
    }

    let(:cluster) { MigrateK8sServiceIntegration::Cluster.instance_type.last! }
    let(:platform) { cluster.platform_kubernetes }

    it 'migrates the KubernetesService template to Platform::Kubernetes' do
      expect { migrate! }.to change { MigrateK8sServiceIntegration::Cluster.count }.by(1)

      expect(cluster).to be_enabled
      expect(cluster).to be_user
      expect(cluster).to_not be_managed
      expect(cluster.environment_scope).to eq('*')
      expect(platform.api_url).to eq('https://sample.kubernetes.com')
      expect(platform.ca_cert).to eq('ca_pem-sample')
      expect(platform.namespace).to eq('prod')
      expect(platform.token).to eq('token-sample')
    end
  end

  context 'non-template service' do
    let!(:service) {
      MigrateK8sServiceIntegration::Service.create!(
        active: true,
        template: false,
        category: 'deployment',
        type: 'KubernetesService',
        properties: "{\"namespace\":\"prod\",\"api_url\":\"https://sample.kubernetes.com\",\"ca_pem\":\"ca_pem-sample\",\"token\":\"token-sample\"}"
      )
    }

    it 'migrates the KubernetesService template to Platform::Kubernetes' do
      expect { migrate! }.to change { MigrateK8sServiceIntegration::Cluster.count }.by(0)
    end
  end
end
