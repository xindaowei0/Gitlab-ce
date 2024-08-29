# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::BulkImports::SourceUsersAttributesWorker, feature_category: :importers do
  let_it_be(:bulk_import) { create(:bulk_import) }

  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project) }
  let_it_be(:bulk_import_entity_1) do
    create(:bulk_import_entity, :project_entity, project: project, bulk_import: bulk_import)
  end

  let_it_be(:bulk_import_entity_2) do
    create(:bulk_import_entity, :group_entity, group: group, bulk_import: bulk_import)
  end

  describe '#perform' do
    subject(:perform) { described_class.new.perform(bulk_import.id, true) }

    it 'executes UpdateSourceUsersService' do
      service_double = instance_double(Import::BulkImports::UpdateSourceUsersService)
      allow(service_double).to receive(:execute)

      expect(Import::BulkImports::UpdateSourceUsersService).to receive(:new).with(
        namespace: project.root_ancestor,
        bulk_import: bulk_import,
        force: true
      ).and_return(service_double).ordered

      expect(Import::BulkImports::UpdateSourceUsersService).to receive(:new).with(
        namespace: group,
        bulk_import: bulk_import,
        force: true
      ).and_return(service_double).ordered

      perform
    end
  end
end
