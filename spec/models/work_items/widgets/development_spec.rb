# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::Widgets::Development, feature_category: :team_planning do
  describe '.type' do
    subject { described_class.type }

    it { is_expected.to eq(:development) }
  end

  describe '#type' do
    subject { described_class.new(build_stubbed(:work_item)).type }

    it { is_expected.to eq(:development) }
  end

  describe 'will_auto_close_by_merge_request' do
    let_it_be(:group) { create(:group) }
    let_it_be_with_reload(:project) { create(:project, group: group) }
    let_it_be(:merge_request) { create(:merge_request, source_project: project) }

    subject { described_class.new(work_item).will_auto_close_by_merge_request }

    context 'when work item exists at the project level' do
      let_it_be_with_reload(:work_item) { create(:work_item, project: project) }

      context 'when autoclose_referenced_issues is enabled in the project' do
        context 'when work item is open' do
          context 'when no merge request closing issue exists' do
            it { is_expected.to be_falsey }
          end

          context 'when merge request closing issue exists' do
            before_all do
              create(:merge_requests_closing_issues, issue_id: work_item.id, merge_request_id: merge_request.id)
            end

            it { is_expected.to be_truthy }
          end
        end

        context 'when work item is closed' do
          before_all do
            work_item.update!(state: :closed)
          end

          context 'when no merge request closing issue exists' do
            it { is_expected.to be_falsey }
          end

          context 'when merge request closing issue exists' do
            before_all do
              create(:merge_requests_closing_issues, issue_id: work_item.id, merge_request_id: merge_request.id)
            end

            it { is_expected.to be_falsey }
          end
        end
      end

      context 'when autoclose_referenced_issues is disabled in the project' do
        before_all do
          project.update!(autoclose_referenced_issues: false)
        end

        context 'when work item is open' do
          context 'when no merge request closing issue exists' do
            it { is_expected.to be_falsey }
          end

          context 'when merge request closing issue exists' do
            before_all do
              create(:merge_requests_closing_issues, issue_id: work_item.id, merge_request_id: merge_request.id)
            end

            it { is_expected.to be_falsey }
          end
        end

        context 'when work item is closed' do
          before_all do
            work_item.update!(state: :closed)
          end

          context 'when no merge request closing issue exists' do
            it { is_expected.to be_falsey }
          end

          context 'when merge request closing issue exists' do
            before_all do
              create(:merge_requests_closing_issues, issue_id: work_item.id, merge_request_id: merge_request.id)
            end

            it { is_expected.to be_falsey }
          end
        end
      end
    end

    context 'when work item exists at the group level' do
      let_it_be_with_reload(:work_item) { create(:work_item, :group_level, namespace: group) }

      context 'when work item is open' do
        context 'when no merge request closing issue exists' do
          it { is_expected.to be_falsey }
        end

        context 'when merge request closing issue exists' do
          before_all do
            create(:merge_requests_closing_issues, issue_id: work_item.id, merge_request_id: merge_request.id)
          end

          it { is_expected.to be_truthy }
        end
      end

      context 'when work item is closed' do
        before_all do
          work_item.update!(state: :closed)
        end

        context 'when no merge request closing issue exists' do
          it { is_expected.to be_falsey }
        end

        context 'when merge request closing issue exists' do
          before_all do
            create(:merge_requests_closing_issues, issue_id: work_item.id, merge_request_id: merge_request.id)
          end

          it { is_expected.to be_falsey }
        end
      end
    end
  end
end
