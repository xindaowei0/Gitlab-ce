# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillSecurityProjectTrackedContextsDefaultBranch,
  feature_category: :vulnerability_management do
  let(:tracked_contexts) { table(:security_project_tracked_contexts) }
  let(:organizations) { table(:organizations) }
  let(:namespaces) { table(:namespaces) }
  let(:project_settings) { table(:project_settings) }
  let(:projects) { described_class::Project }
  let(:user) { create(:user) } # rubocop:disable RSpec/FactoriesInMigrationSpecs -- Need an instance of the model

  let!(:project_with_default_branch) do
    create_project(path: 'project-with-default-branch', default_branch: 'master', with_vulnerabilities: true)
  end

  let!(:project_with_other_default_branch) do
    create_project(path: 'project-with-main-branch', default_branch: 'main', with_vulnerabilities: true)
  end

  let!(:project_with_empty_repository) { create_project(path: 'project-with-empty-repo', with_vulnerabilities: true) }
  let!(:project_without_vulnerabilities) do
    create_project(path: 'project-with-no-vulnerabilities', default_branch: 'master', with_vulnerabilities: false)
  end

  subject(:perform_migration) do
    described_class.new(
      start_id: Project.minimum(:id),
      end_id: Project.maximum(:id),
      batch_table: :project_settings,
      batch_column: :project_id,
      sub_batch_size: 100,
      pause_ms: 0,
      connection: ActiveRecord::Base.connection
    ).perform
  end

  it 'creates security_project_tracked_contexts records for all projects with default branches' do
    expect { perform_migration }.to change { tracked_contexts.count }.by(2)

    expect(find_context(project_with_default_branch)).to have_attributes(
      project_id: project_with_default_branch.id,
      context_name: 'master',
      context_type: 1, # branch
      state: 2, # tracked
      is_default: true
    )

    expect(find_context(project_with_other_default_branch)).to have_attributes(
      project_id: project_with_other_default_branch.id,
      context_name: 'main',
      context_type: 1, # branch
      state: 2, # tracked
      is_default: true
    )
  end

  it 'does not create records for projects with empty default branch' do
    perform_migration

    expect(tracked_contexts.where(
      project_id: project_with_empty_repository.id
    )).to be_empty
  end

  it 'handles conflicts gracefully when record already exists' do
    # Pre-create a record
    tracked_contexts.create!(
      project_id: project_with_default_branch.id,
      context_name: 'master',
      context_type: 1,
      state: 1, # untracked
      is_default: false
    )

    expect { perform_migration }.to change { tracked_contexts.count }.by(1)

    # Verify the existing record was not modified
    context_record = tracked_contexts.find_by(
      project_id: project_with_default_branch.id
    )
    expect(context_record.state).to eq(1) # still untracked
    expect(context_record.is_default).to be_falsey
  end

  context 'when there are no projects in the batch' do
    before do
      Project.delete_all
    end

    it 'does not create any records' do
      expect { perform_migration }.not_to change { tracked_contexts.count }
    end
  end

  def create_project(default_branch: nil, with_vulnerabilities: false, **attributes)
    attributes[:name] ||= attributes[:path]

    organization = organizations.create!(
      name: attributes[:name],
      path: attributes[:path]
    )

    namespace = namespaces.create!(
      name: attributes[:name],
      path: attributes[:path],
      organization_id: organization.id
    )

    project = projects.create!(
      namespace_id: namespace.id,
      project_namespace_id: namespace.id,
      organization_id: organization.id,
      **attributes
    )

    project_settings.create!(project_id: project.id, has_vulnerabilities: with_vulnerabilities)

    create_repo(project, default_branch) if default_branch

    project
  end

  def create_repo(project, default_branch)
    return if project.repository.exists?

    project.create_repository(default_branch)
    project.repository.create_file(user, 'README.md', '# Test readme',
      **file_params.merge(branch_name: default_branch))
  end

  def file_params
    {
      message: 'Initial commit',
      author_email: user.email,
      author_name: user.name
    }
  end

  def find_context(project)
    tracked_contexts.find_by(
      project_id: project.id
    )
  end
end
