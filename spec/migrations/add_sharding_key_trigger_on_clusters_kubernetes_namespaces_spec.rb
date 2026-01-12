# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe AddShardingKeyTriggerOnClustersKubernetesNamespaces, feature_category: :deployment_management do
  let(:organizations) { table(:organizations) }
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let(:clusters) { table(:clusters) }
  let(:clusters_namespaces) { table(:clusters_kubernetes_namespaces) }

  let(:organization) { organizations.create!(name: 'organization', path: 'organization') }
  let(:namespace) { namespaces.create!(name: 'namespace', path: 'namespace', organization_id: organization.id) }
  let(:group) do
    namespaces.create!(name: 'test-group', path: 'test-group', type: 'Group', organization_id: organization.id)
  end

  let(:project) do
    projects.create!(name: 'project', path: 'project', project_namespace_id: namespace.id, namespace_id: namespace.id,
      organization_id: organization.id)
  end

  let(:cluster_with_organization_id) do
    clusters.create!(name: 'cluster1', cluster_type: 1, organization_id: organization.id)
  end

  let(:cluster_with_group_id) do
    clusters.create!(name: 'cluster_with_group_id', cluster_type: 1, group_id: group.id)
  end

  let(:cluster_with_project_id) do
    clusters.create!(name: 'cluster_with_group_id', cluster_type: 1, project_id: project.id)
  end

  describe '#up' do
    before do
      migrate!
    end

    context 'when inserting new records' do
      it 'sets sharding key columns from the parent clusters table' do
        kube_namespace1 = clusters_namespaces.create!(cluster_id: cluster_with_organization_id.id,
          namespace: 'namespace1', organization_id: nil, group_id: nil, sharding_project_id: nil)
        kube_namespace2 = clusters_namespaces.create!(cluster_id: cluster_with_group_id.id,
          namespace: 'namespace2', organization_id: nil, group_id: nil, sharding_project_id: nil)
        kube_namespace3 = clusters_namespaces.create!(cluster_id: cluster_with_project_id.id,
          namespace: 'namespace3', organization_id: nil, group_id: nil, sharding_project_id: nil)

        kube_namespace1.reload
        expect(kube_namespace1.organization_id).to eq(organization.id)
        expect(kube_namespace1.group_id).to be_nil
        expect(kube_namespace1.sharding_project_id).to be_nil

        kube_namespace2.reload
        expect(kube_namespace2.organization_id).to be_nil
        expect(kube_namespace2.group_id).to eq(group.id)
        expect(kube_namespace2.sharding_project_id).to be_nil

        kube_namespace3.reload
        expect(kube_namespace3.organization_id).to be_nil
        expect(kube_namespace3.group_id).to be_nil
        expect(kube_namespace3.sharding_project_id).to eq(project.id)
      end
    end

    context 'when updating existing records' do
      it 'sets sharding key columns when updating a record without them' do
        ActiveRecord::Base.connection.execute(
          <<~SQL
            DROP TRIGGER IF EXISTS trigger_clusters_kubernetes_namespaces_sharding_key ON clusters_kubernetes_namespaces;

            ALTER TABLE clusters_kubernetes_namespaces DROP CONSTRAINT IF EXISTS check_clusters_kubernetes_namespaces_sharding_key;
          SQL
        )

        kube_namespace1 = clusters_namespaces.create!(cluster_id: cluster_with_organization_id.id,
          namespace: 'namespace1', organization_id: nil, group_id: nil, sharding_project_id: nil)
        kube_namespace1.reload
        expect(kube_namespace1.organization_id).to be_nil
        expect(kube_namespace1.group_id).to be_nil
        expect(kube_namespace1.sharding_project_id).to be_nil

        kube_namespace2 = clusters_namespaces.create!(cluster_id: cluster_with_group_id.id,
          namespace: 'namespace2', organization_id: nil, group_id: nil, sharding_project_id: nil)
        kube_namespace2.reload
        expect(kube_namespace2.organization_id).to be_nil
        expect(kube_namespace2.group_id).to be_nil
        expect(kube_namespace2.sharding_project_id).to be_nil

        kube_namespace3 = clusters_namespaces.create!(cluster_id: cluster_with_project_id.id,
          namespace: 'namespace3', organization_id: nil, group_id: nil, sharding_project_id: nil)
        kube_namespace3.reload
        expect(kube_namespace3.organization_id).to be_nil
        expect(kube_namespace3.group_id).to be_nil
        expect(kube_namespace3.sharding_project_id).to be_nil

        ActiveRecord::Base.connection.execute(
          <<~SQL
            ALTER TABLE clusters_kubernetes_namespaces ADD CONSTRAINT check_clusters_kubernetes_namespaces_sharding_key CHECK (num_nonnulls(group_id, organization_id, sharding_project_id) = 1) NOT VALID;

            CREATE TRIGGER trigger_clusters_kubernetes_namespaces_sharding_key BEFORE INSERT OR UPDATE ON clusters_kubernetes_namespaces FOR EACH ROW EXECUTE FUNCTION clusters_kubernetes_namespaces_sharding_key();
          SQL
        )

        # Update the record to trigger the function
        kube_namespace1.update!(namespace: 'namespace1_updated')
        kube_namespace1.reload

        expect(kube_namespace1.organization_id).to eq(organization.id)
        expect(kube_namespace1.group_id).to be_nil
        expect(kube_namespace1.sharding_project_id).to be_nil

        # Update the record to trigger the function
        kube_namespace2.update!(namespace: 'namespace2_updated')
        kube_namespace2.reload

        expect(kube_namespace2.organization_id).to be_nil
        expect(kube_namespace2.group_id).to eq(group.id)
        expect(kube_namespace2.sharding_project_id).to be_nil

        # Update the record to trigger the function
        kube_namespace3.update!(namespace: 'namespace3_updated')
        kube_namespace3.reload

        expect(kube_namespace3.organization_id).to be_nil
        expect(kube_namespace3.group_id).to be_nil
        expect(kube_namespace3.sharding_project_id).to eq(project.id)
      end
    end
  end
end
