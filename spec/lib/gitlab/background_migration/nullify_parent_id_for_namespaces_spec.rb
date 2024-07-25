# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::NullifyParentIdForNamespaces, feature_category: :groups_and_projects do
  let(:namespaces) { table(:namespaces) }

  let!(:parent) { namespaces.create!(name: 'Group1', type: 'Group', path: 'space1') }

  let!(:namespace_1) { namespaces.create!(name: 'project_1', path: 'project_1', type: 'Project', parent_id: parent.id) }
  let!(:namespace_2) { namespaces.create!(name: 'project_2', path: 'project_2', type: 'Project', parent_id: parent.id) }
  let!(:namespace_3) { namespaces.create!(name: 'project_3', path: 'project_3', type: 'Project', parent_id: parent.id) }
  let!(:namespace_4) { namespaces.create!(name: 'project_4', path: 'project_4', type: 'Project', parent_id: parent.id) }

  subject(:background_migration) do
    described_class.new(
      start_id: namespace_1.id,
      end_id: namespace_4.id,
      batch_table: :namespaces,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    ).perform
  end

  it 'nullifies the `parent_id` column of namespaces whose parent\'s do not exist' do
    parent.destroy!

    expect { background_migration }.to change { namespaces.where(parent_id: nil).count }.from(0).to(4)
  end
end
