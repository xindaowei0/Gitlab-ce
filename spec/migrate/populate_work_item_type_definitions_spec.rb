# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe PopulateWorkItemTypeDefinitions, feature_category: :team_planning do
  let(:work_item_types_table_name) { '_test_work_item_types' }
  let(:work_item_type_definitions_table_name) { '_test_work_item_type_definitions' }
  let(:work_item_type_definition_attributes) { described_class::WORK_ITEM_TYPE_ATTRIBUTES }

  let(:fake_work_item_type_klass) do
    Class.new(ApplicationRecord) { self.table_name = work_item_types_table_name }
  end

  let(:fake_work_item_type_definition_klass) do
    Class.new(ApplicationRecord) { self.table_name = work_item_type_definitions_table_name }
  end

  before do
    stub_const('PopulateCorrectedWorkItemTypes::WorkItemTypeDefinition', fake_work_item_type_definition_klass)

    # create the table and give it a primary key id
    ApplicationRecord.execute(<<~SQL.squish)
      CREATE TABLE #{work_item_types_table_name} (
          id bigint NOT NULL,
          name text NOT NULL,
          base_type smallint NOT NULL
      );
      ALTER TABLE ONLY #{work_item_types_table_name}
          ADD CONSTRAINT #{work_item_types_table_name}_pkey PRIMARY KEY (id);

      CREATE TABLE #{work_item_type_definitions_table_name} (
          id bigint NOT NULL,
          name text NOT NULL,
          base_type smallint NOT NULL
      );
      ALTER TABLE ONLY #{work_item_type_definitions_table_name}
          ADD CONSTRAINT #{work_item_type_definitions_table_name}_pkey PRIMARY KEY (id);
    SQL
  end

  after do
    ApplicationRecord.connection.execute(<<~SQL.squish)
      DROP TABLE IF EXISTS #{work_item_types_table_name};
      DROP TABLE IF EXISTS #{work_item_type_definitions_table_name};
    SQL
  end

  shared_examples "all records correctly updated" do
    migrate!

    expect(fake_work_item_type_definition_klass.all.map(&:id)).to match((1..9).to_a)
  end

  describe '#up' do
    context 'when all is correct already' do
      let!(:issue_type) { table(work_item_types_table_name).create!(id: 1, name: 'issue', base_type: 0) }
      let!(:incident_type) { table(work_item_types_table_name).create!(id: 2, name: 'incident', base_type: 1) }
      let!(:test_case_type) { table(work_item_types_table_name).create!(id: 3, name: 'test_case', base_type: 2) }
      let!(:requirement_type) { table(work_item_types_table_name).create!(id: 4, name: 'requirement', base_type: 3) }
      let!(:task_type) { table(work_item_types_table_name).create!(id: 5, name: 'task', base_type: 4) }
      let!(:objective_type) { table(work_item_types_table_name).create!(id: 6, name: 'objective', base_type: 5) }
      let!(:key_result_type) { table(work_item_types_table_name).create!(id: 7, name: 'key_result', base_type: 6) }
      let!(:epic_type) { table(work_item_types_table_name).create!(id: 8, name: 'epic', base_type: 7) }
      let!(:ticket_type) { table(work_item_types_table_name).create!(id: 9, name: 'ticket', base_type: 8) }

      it_behaves_like "all records correctly updated"
    end

    context 'when some records are incorrect' do
      let!(:issue_type) { table(work_item_types_table_name).create!(id: 1, name: 'issue', base_type: 0) }
      let!(:incident_type) { table(work_item_types_table_name).create!(id: 2, name: 'incident', base_type: 1) }
      let!(:test_case_type) { table(work_item_types_table_name).create!(id: 3, name: 'test_case', base_type: 2) }
      let!(:requirement_type) { table(work_item_types_table_name).create!(id: 4, name: 'requirement', base_type: 3) }
      let!(:task_type) { table(work_item_types_table_name).create!(id: 5, name: 'task', base_type: 4) }
      # simulating the sequence going funny here and the IDs are way too high
      let!(:objective_type) { table(work_item_types_table_name).create!(id: 23, name: 'objective', base_type: 5) }
      let!(:key_result_type) { table(work_item_types_table_name).create!(id: 28, name: 'key_result', base_type: 6) }
      let!(:epic_type) { table(work_item_types_table_name).create!(id: 3434, name: 'epic', base_type: 7) }
      let!(:ticket_type) { table(work_item_types_table_name).create!(id: 8888888, name: 'ticket', base_type: 8) }

      it_behaves_like "all records correctly updated"
    end

    context 'when all records are incorrect' do
      let!(:issue_type) { table(work_item_types_table_name).create!(id: 111, name: 'issue', base_type: 0) }
      let!(:incident_type) { table(work_item_types_table_name).create!(id: 112, name: 'incident', base_type: 1) }
      let!(:test_case_type) { table(work_item_types_table_name).create!(id: 113, name: 'test_case', base_type: 2) }
      let!(:requirement_type) { table(work_item_types_table_name).create!(id: 114, name: 'requirement', base_type: 3) }
      let!(:task_type) { table(work_item_types_table_name).create!(id: 115, name: 'task', base_type: 4) }
      let!(:objective_type) { table(work_item_types_table_name).create!(id: 116, name: 'objective', base_type: 5) }
      let!(:key_result_type) { table(work_item_types_table_name).create!(id: 117, name: 'key_result', base_type: 6) }
      let!(:epic_type) { table(work_item_types_table_name).create!(id: 118, name: 'epic', base_type: 7) }
      let!(:ticket_type) { table(work_item_types_table_name).create!(id: 191, name: 'ticket', base_type: 8) }

      it_behaves_like "all records correctly updated"
    end
  end
end
