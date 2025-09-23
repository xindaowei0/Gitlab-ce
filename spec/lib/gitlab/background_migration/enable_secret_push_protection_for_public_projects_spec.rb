# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::EnableSecretPushProtectionForPublicProjects, feature_category: :secret_detection do
  let(:projects_table) { table(:projects) }
  let(:namespaces_table) { table(:namespaces) }
  let(:organizations_table) { table(:organizations) }
  let(:project_features_table) { table(:project_features) }
  let(:project_security_settings_table) { table(:project_security_settings) }
  let(:non_null_project_features) { { pages_access_level: ProjectFeature::ENABLED } } # 20
  let(:organization) { organizations_table.create!(name: 'Test Organization', path: 'test-org') }
  let(:gitlab_organization) { organizations_table.create!(name: 'GitLab', path: 'gitlab') }
  let(:public_visibility)  { Gitlab::VisibilityLevel::PUBLIC } # 20
  let(:repository_enabled) { ProjectFeature::ENABLED } # 20

  let(:gitlab_org_namespace) do
    namespaces_table.create!(
      id: 1,
      name: 'gitlab-org',
      path: 'gitlab-org',
      type: 'Group',
      organization_id: gitlab_organization.id
    )
  end

  let(:project_namespace_1) do
    namespaces_table.create!(
      id: 2,
      name: 'project-1',
      path: 'project-1',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:project_namespace_2) do
    namespaces_table.create!(
      id: 3,
      name: 'project-2',
      path: 'project-2',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:project_namespace_3) do
    namespaces_table.create!(
      id: 4,
      name: 'project-3',
      path: 'project-3',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:private_project_namespace) do
    namespaces_table.create!(
      id: 5,
      name: 'private-project',
      path: 'private-project',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:internal_project_namespace) do
    namespaces_table.create!(
      id: 6,
      name: 'internal-project',
      path: 'internal-project',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:public_private_repo_namespace) do
    namespaces_table.create!(
      id: 7,
      name: 'public-project-private-repo',
      path: 'public-project-private-repo',
      type: 'Project',
      organization_id: organization.id
    )
  end

  let(:migration) do
    described_class.new(
      start_id: 1,
      end_id: 30,
      batch_table: :projects,
      batch_column: :id,
      sub_batch_size: 10,
      pause_ms: 0,
      connection: ActiveRecord::Base.connection
    )
  end

  subject(:perform_migration) { migration.perform }

  describe '#perform' do
    context 'when there are public projects with public repositories' do
      let!(:public_project_without_security_setting) do
        project = projects_table.create!(
          id: 1,
          namespace_id: project_namespace_1.id,
          project_namespace_id: project_namespace_1.id,
          organization_id: organization.id,
          name: 'public-project-1',
          path: 'public-project-1',
          visibility_level: public_visibility
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: repository_enabled,
          **non_null_project_features
        )
        project
      end

      let!(:public_project_with_spp_disabled) do
        project = projects_table.create!(
          id: 2,
          namespace_id: project_namespace_2.id,
          project_namespace_id: project_namespace_2.id,
          organization_id: organization.id,
          name: 'public-project-2',
          path: 'public-project-2',
          visibility_level: public_visibility
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: repository_enabled,
          **non_null_project_features
        )
        project_security_settings_table.create!(
          project_id: project.id,
          secret_push_protection_enabled: false
        )
        project
      end

      let!(:public_project_with_spp_enabled) do
        project = projects_table.create!(
          id: 3,
          namespace_id: project_namespace_3.id,
          project_namespace_id: project_namespace_3.id,
          organization_id: organization.id,
          name: 'public-project-3',
          path: 'public-project-3',
          visibility_level: public_visibility
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: repository_enabled,
          **non_null_project_features
        )
        project_security_settings_table.create!(
          project_id: project.id,
          secret_push_protection_enabled: true
        )
        project
      end

      it 'creates security settings for projects without them and enables SPP' do
        expect { perform_migration }
          .to change { project_security_settings_table.count }.by(1)

        security_setting = project_security_settings_table
          .find_by(project_id: public_project_without_security_setting.id)

        expect(security_setting).to be_present
        expect(security_setting.secret_push_protection_enabled).to be true
      end

      it 'enables SPP for projects with disabled SPP' do
        expect { perform_migration }
          .to change {
            project_security_settings_table.find_by(project_id: public_project_with_spp_disabled.id)
              .secret_push_protection_enabled
          }.from(false).to(true)
      end

      it 'does not change projects that already have SPP enabled' do
        expect { perform_migration }
          .not_to change {
            project_security_settings_table.find_by(project_id: public_project_with_spp_enabled.id)
              .secret_push_protection_enabled
          }
      end
    end

    context 'when there are GitLab-owned projects' do
      let!(:gitlab_org_project) do
        project = projects_table.create!(
          id: 10,
          namespace_id: gitlab_org_namespace.id,
          project_namespace_id: gitlab_org_namespace.id,
          organization_id: gitlab_organization.id,
          name: 'gitlab-project',
          path: 'gitlab-project',
          visibility_level: public_visibility
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: repository_enabled,
          **non_null_project_features
        )
        project
      end

      it 'does not process GitLab-owned projects' do
        expect { perform_migration }
          .not_to change { project_security_settings_table.count }
      end
    end

    context 'when there are private projects' do
      let!(:private_project) do
        project = projects_table.create!(
          id: 20,
          namespace_id: private_project_namespace.id,
          project_namespace_id: private_project_namespace.id,
          organization_id: organization.id,
          name: 'private-project',
          path: 'private-project',
          visibility_level: Gitlab::VisibilityLevel::PRIVATE
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: repository_enabled,
          **non_null_project_features
        )
        project
      end

      it 'does not process private projects' do
        expect { perform_migration }
          .not_to change { project_security_settings_table.count }
      end
    end

    context 'when there are internal projects' do
      let!(:internal_project) do
        project = projects_table.create!(
          id: 25,
          namespace_id: internal_project_namespace.id,
          project_namespace_id: internal_project_namespace.id,
          organization_id: organization.id,
          name: 'internal-project',
          path: 'internal-project',
          visibility_level: Gitlab::VisibilityLevel::INTERNAL
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: repository_enabled,
          **non_null_project_features
        )
        project
      end

      it 'does not process internal projects' do
        expect { perform_migration }
          .not_to change { project_security_settings_table.count }
      end
    end

    context 'when there are public projects with private repositories' do
      let!(:public_project_private_repo) do
        project = projects_table.create!(
          id: 30,
          namespace_id: public_private_repo_namespace.id,
          project_namespace_id: public_private_repo_namespace.id,
          organization_id: organization.id,
          name: 'public-project-private-repo',
          path: 'public-project-private-repo',
          visibility_level: public_visibility
        )
        project_features_table.create!(
          project_id: project.id,
          repository_access_level: ProjectFeature::PRIVATE,
          **non_null_project_features
        )
        project
      end

      it 'does not process public projects with private repositories' do
        expect { perform_migration }
          .not_to change { project_security_settings_table.count }
      end
    end

    context 'when batch is empty' do
      it 'handles empty batches gracefully' do
        # Create a migration with a range that has no matching projects
        empty_migration = described_class.new(
          start_id: 1000,
          end_id: 2000,
          batch_table: :projects,
          batch_column: :id,
          sub_batch_size: 10,
          pause_ms: 0,
          connection: ActiveRecord::Base.connection
        )

        expect { empty_migration.perform }.not_to raise_error
      end
    end
  end
end
