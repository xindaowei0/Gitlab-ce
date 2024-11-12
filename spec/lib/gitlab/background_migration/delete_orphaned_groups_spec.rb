# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::DeleteOrphanedGroups, feature_category: :groups_and_projects do
  let(:namespaces) { table(:namespaces) }
  let!(:parent) { namespaces.create!(name: 'Group1', type: 'Group', path: 'space1') }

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
    it 'destroys namespaces whose parent\'s do not exist' do
      # To keep the test database's schema valid, the dropping will be performing inside a transaction.
      ApplicationRecord.connection.transaction do
        ApplicationRecord.connection.execute("ALTER TABLE namespaces DROP CONSTRAINT fk_7f813d8c90;")
        namespaces.create!(name: 'project_1', path: 'project_1', type: 'Project', parent_id: parent.id)
        namespaces.create!(name: 'project_2', path: 'project_2', type: 'Project', parent_id: parent.id)
        namespaces.create!(name: 'project_3', path: 'project_3', type: 'Project', parent_id: parent.id)
        namespaces.create!(name: 'project_4', path: 'project_4', type: 'Project', parent_id: parent.id)

        parent.destroy!

        expect { background_migration }.to change { namespaces.count }.from(4).to(0)

        ApplicationRecord.connection.execute("ABORT")
      end
    end
  end
end
