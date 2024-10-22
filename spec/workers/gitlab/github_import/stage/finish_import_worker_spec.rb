# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::GithubImport::Stage::FinishImportWorker, feature_category: :importers do
  let_it_be(:project) { create(:project) }
  let(:import_state) { create(:import_state, :started, project: project) }

  subject(:worker) { described_class.new }

  before do
    project.build_or_assign_import_data(data: { user_contribution_mapping_enabled: true })
  end

  it_behaves_like Gitlab::GithubImport::StageMethods

  describe '#perform' do
    it 'marks the import as finished and reports import statistics' do
      allow(project).to receive(:import_state).and_return(import_state)

      expect(project).to receive(:after_import)
      expect_next_instance_of(Gitlab::Import::Metrics) do |instance|
        expect(instance).to receive(:track_finished_import)
        expect(instance).to receive(:duration).and_return(3.005)
      end

      expect(Gitlab::GithubImport::Logger)
        .to receive(:info)
              .with(
                {
                  message: 'GitHub project import finished',
                  import_stage: 'Gitlab::GithubImport::Stage::FinishImportWorker',
                  object_counts: {
                    'fetched' => {},
                    'imported' => {}
                  },
                  project_id: project.id,
                  duration_s: 3.01
                }
              )

      worker.import(double(:client), project)
    end

    context 'when the reference store is empty' do
      it 'checks the reference store and does not push placeholder references' do
        allow(project).to receive(:import_state).and_return(import_state)
        allow(worker).to receive(:reference_store_pending?).and_return(false)

        expect(worker).to receive(:reference_store_pending?)
        expect_next_instance_of(Gitlab::Import::Metrics) do |instance|
          expect(instance).to receive(:track_finished_import)
          expect(instance).to receive(:duration).and_return(3.005)
        end
        expect(::Import::PlaceholderReferences::LoadService)
          .not_to receive(:new)

        worker.import(double(:client), project)
      end
    end

    context 'when the reference store is not empty' do
      it 'checks the reference store and loads placeholder references' do
        allow(project).to receive(:import_state).and_return(import_state)
        allow_next_instance_of(::Import::PlaceholderReferences::Store) do |instance|
          allow(instance).to receive(:any?).and_return(true)
        end

        expect(worker).to receive(:reference_store_pending?)
        expect(::Import::PlaceholderReferences::LoadService)
        .to receive(:new)
        .with(
          import_source: ::Import::SOURCE_GITHUB,
          import_uid: project.import_state.id)

        worker.import(double(:client), project)
      end
    end
  end
end
