# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::DestroyRedundantProjectMemberships, feature_category: :groups_and_projects do
  def create_project(name, parent_group)
    project_namespace = namespaces_table.create!(
      name: name,
      parent_id: parent_group.id,
      path: name
    )
    project_namespace.update!(traversal_ids: [parent_group.id, project_namespace.id])

    projects_table.create!(
      name: name,
      namespace_id: parent_group.id,
      project_namespace_id: project_namespace.id,
      path: name
    )
  end

  def create_member(user, source, access_level)
    source_type = source.respond_to?(:project_namespace_id) ? 'Project' : 'Group'

    member_namespace_id = if source_type == 'Project'
                            source.project_namespace_id
                          else
                            source.id
                          end

    members_table.create!(
      user_id: user.id,
      source_type: source_type,
      source_id: source.id,
      access_level: access_level,
      # Required values.
      notification_level: 0,
      member_namespace_id: member_namespace_id
    )
  end

  def create_project_authorization(user, project, access_level)
    project_authorizations_table.create!(user_id: user.id, project_id: project.id, access_level: access_level)
  end

  let!(:users_table) { table(:users) }
  let!(:members_table) { table(:members) }
  let!(:namespaces_table) { table(:namespaces) }
  let!(:projects_table) { table(:projects) }
  let!(:project_authorizations_table) { table(:project_authorizations) }

  let!(:user) { users_table.create!(name: 'user1', projects_limit: 0) }

  let!(:groups) do
    4.times.map do |index|
      name = "group#{index}"
      namespaces_table.create!(name: name, path: name)
    end
  end

  let!(:projects) do
    4.times.map do |index|
      name = "project#{index}"
      create_project(name, groups[index])
    end
  end

  # Only a project member.
  let!(:project0_member) { create_member(user, projects[0], Gitlab::Access::DEVELOPER) }
  let!(:pa0) { create_project_authorization(user, projects[0], Gitlab::Access::DEVELOPER) }
  # Only a group member.
  let!(:group1_member) { create_member(user, groups[1], Gitlab::Access::DEVELOPER) }
  let!(:pa1) { create_project_authorization(user, projects[1], Gitlab::Access::DEVELOPER) }
  # Group and project member but project member is important.
  let!(:group2_member) { create_member(user, groups[2], Gitlab::Access::REPORTER) }
  let!(:project2_member) { create_member(user, projects[2], Gitlab::Access::DEVELOPER) }
  let!(:pa2) { create_project_authorization(user, projects[2], Gitlab::Access::DEVELOPER) }
  # Group and project member but project member is redundant.
  let!(:group3_member) { create_member(user, groups[3], Gitlab::Access::DEVELOPER) }
  let!(:project3_member) { create_member(user, projects[3], Gitlab::Access::REPORTER) }
  let!(:pa3) { create_project_authorization(user, projects[3], Gitlab::Access::DEVELOPER) }

  subject(:migration) do
    described_class.new(
      start_id: projects.first.id,
      end_id: projects.last.id,
      batch_table: :projects,
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      # job_arguments: [],
      connection: ApplicationRecord.connection
    )
  end

  describe '#perform' do
    before do
      migration.perform
    end

    it 'removed redundant memberships' do
      expect(group1_member.reload).to be_present
      expect(group2_member.reload).to be_present
      expect(group3_member.reload).to be_present

      expect(project0_member.reload).to be_present
      expect(project2_member.reload).to be_present
      expect(projects_table.where(id: project3_member.id)).to be_empty
    end
  end
end
