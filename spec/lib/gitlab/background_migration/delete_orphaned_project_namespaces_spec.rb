# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::DeleteOrphanedProjectNamespaces, feature_category: :groups_and_projects do
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let!(:parent) { namespaces.create!(name: 'Group', type: 'Group', path: 'space1') }
  let!(:group) { namespaces.create!(name: 'GitLab', type: 'Group', path: 'group1') }

  subject(:background_migration) do
    described_class.new(
      start_id: namespaces.without(parent).minimum(:id),
      end_id: namespaces.maximum(:id),
      batch_table: :namespaces,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    ).perform
  end

  describe '#perform' do
    before do
      # Remove constraint to allow creation of invalid records
      ApplicationRecord.connection.execute("ALTER TABLE namespaces DROP CONSTRAINT fk_7f813d8c90;")
    end

    after do
      # Re-create constraint after the test
      ApplicationRecord.connection.execute(<<~SQL)
        ALTER TABLE ONLY namespaces ADD CONSTRAINT fk_7f813d8c90
        FOREIGN KEY (parent_id) REFERENCES namespaces(id) ON DELETE RESTRICT NOT VALID;
      SQL
    end

    it 'processes orphaned projects correctly' do
      (1..4).map do |i|
        namespaces.create!(name: "Project #{i}", path: "project_#{i}", type: 'Project', parent_id: parent.id)
        namespaces.create!(name: "Group #{i}", path: "group_#{i}", type: 'Group', parent_id: group.id)
      end

      project_namespace = namespaces.create!(
        name: "Project 5",
        path: "project_5",
        type: 'Project',
        parent_id: group.id
      )
      projects.create!(
        namespace_id: group.id,
        project_namespace_id: project_namespace.id,
        name: 'Project 5',
        path: 'project_5'
      )

      parent.destroy!

      expect { background_migration }.to change { namespaces.count }.from(10).to(6)
    end
  end
end
