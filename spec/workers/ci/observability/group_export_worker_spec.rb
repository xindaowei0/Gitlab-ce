# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::Observability::GroupExportWorker, feature_category: :observability do
  describe '#perform' do
    subject(:perform_export) do
      if days_ago.nil?
        described_class.new.perform(group_id)
      else
        described_class.new.perform(group_id, days_ago)
      end
    end

    let_it_be(:group) { create(:group) }
    let(:group_id) { group.id }
    let(:days_ago) { nil }

    before do
      allow(Ci::Observability::ExportWorker).to receive(:perform_async)
    end

    context 'when group does not exist' do
      let(:group_id) { non_existing_record_id }

      it 'does not raise an error' do
        expect { perform_export }.not_to raise_error
      end

      it 'does not enqueue any ExportWorker jobs' do
        perform_export

        expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async)
      end
    end

    context 'when group exists' do
      let_it_be(:project) { create(:project, group: group) }
      let_it_be(:old_pipeline) { create(:ci_pipeline, :success, project: project, created_at: 15.days.ago) }
      let_it_be(:recent_pipeline) { create(:ci_pipeline, :success, project: project, created_at: 5.days.ago) }
      let_it_be(:running_pipeline) { create(:ci_pipeline, :running, project: project, created_at: 2.days.ago) }

      it 'enqueues ExportWorker for completed pipelines from the past 10 days' do
        perform_export

        expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
        expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(old_pipeline.id)
        expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(running_pipeline.id)
      end

      context 'with subgroups' do
        let_it_be(:subgroup) { create(:group, parent: group) }
        let_it_be(:subgroup_project) { create(:project, group: subgroup) }
        let_it_be(:subgroup_pipeline) do
          create(:ci_pipeline, :success, project: subgroup_project, created_at: 4.days.ago)
        end

        context 'when subgroup does not have group_o11y_setting' do
          it 'enqueues ExportWorker for subgroup projects' do
            perform_export

            expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
            expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(subgroup_pipeline.id)
          end
        end

        context 'when subgroup has group_o11y_setting' do
          let_it_be(:group_o11y_setting) { create(:observability_group_o11y_setting, group: subgroup) }

          it 'skips subgroup and its projects' do
            perform_export

            expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
            expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(subgroup_pipeline.id)
          end
        end

        context 'with nested subgroups' do
          let_it_be(:nested_subgroup) { create(:group, parent: subgroup) }
          let_it_be(:nested_project) { create(:project, group: nested_subgroup) }
          let_it_be(:nested_pipeline) do
            create(:ci_pipeline, :success, project: nested_project, created_at: 6.days.ago)
          end

          context 'when nested subgroup does not have group_o11y_setting' do
            it 'enqueues ExportWorker for nested subgroup projects' do
              perform_export

              expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
              expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(subgroup_pipeline.id)
              expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(nested_pipeline.id)
            end
          end

          context 'when nested subgroup has group_o11y_setting' do
            let_it_be(:nested_group_o11y_setting) { create(:observability_group_o11y_setting, group: nested_subgroup) }

            it 'skips nested subgroup but processes parent subgroup' do
              perform_export

              expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
              expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(subgroup_pipeline.id)
              expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(nested_pipeline.id)
            end
          end

          context 'when parent subgroup has group_o11y_setting' do
            let_it_be(:parent_group_o11y_setting) { create(:observability_group_o11y_setting, group: subgroup) }

            it 'skips parent subgroup and nested subgroup' do
              perform_export

              expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
              expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(subgroup_pipeline.id)
              expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(nested_pipeline.id)
            end
          end
        end
      end

      context 'with different pipeline statuses' do
        let_it_be(:failed_pipeline) { create(:ci_pipeline, :failed, project: project, created_at: 7.days.ago) }
        let_it_be(:canceled_pipeline) { create(:ci_pipeline, :canceled, project: project, created_at: 8.days.ago) }
        let_it_be(:skipped_pipeline) { create(:ci_pipeline, :skipped, project: project, created_at: 9.days.ago) }

        it 'enqueues ExportWorker for all completed statuses' do
          perform_export

          expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(recent_pipeline.id)
          expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(failed_pipeline.id)
          expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(canceled_pipeline.id)
          expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(skipped_pipeline.id)
        end
      end

      context 'with custom days_ago parameter' do
        let_it_be(:pipeline_3_days_ago) { create(:ci_pipeline, :success, project: project, created_at: 3.days.ago) }
        let_it_be(:pipeline_7_days_ago) { create(:ci_pipeline, :success, project: project, created_at: 7.days.ago) }

        let(:days_ago) { 5 }

        it 'enqueues ExportWorker only for pipelines from the past days_ago days' do
          perform_export

          expect(Ci::Observability::ExportWorker).to have_received(:perform_async).with(pipeline_3_days_ago.id)
          expect(Ci::Observability::ExportWorker).not_to have_received(:perform_async).with(pipeline_7_days_ago.id)
        end
      end

      context 'with invalid days_ago parameter' do
        context 'when days_ago is zero' do
          let(:days_ago) { 0 }

          it 'raises an ArgumentError' do
            expect { perform_export }.to raise_error(ArgumentError, 'days_ago must be a positive number')
          end
        end

        context 'when days_ago is explicitly nil' do
          it 'raises an ArgumentError' do
            expect do
              described_class.new.perform(group_id, nil)
            end.to raise_error(ArgumentError, 'days_ago must be a positive number')
          end
        end
      end
    end
  end
end
