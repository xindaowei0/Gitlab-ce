# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::DataSync::Widgets::Notes, feature_category: :team_planning do
  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) { create(:group, developers: [current_user]) }

  let_it_be_with_reload(:work_item) { create(:work_item) }
  let_it_be_with_reload(:target_work_item) { create(:work_item) }

  let_it_be(:label_event) { create(:resource_label_event, issue: work_item) }
  let_it_be(:milestone_event) { create(:resource_milestone_event, issue: work_item) }
  let_it_be(:state_event) { create(:resource_state_event, issue: work_item) }

  let_it_be(:system_note_with_description_version_metadata) do
    create(:system_note, project: work_item.project, noteable: work_item).tap do |system_note|
      description_version = create(:description_version, issue: work_item)
      create(:system_note_metadata, description_version: description_version, note: system_note)
    end
  end

  let_it_be(:system_note_with_other_metadata) do
    create(:system_note, project: work_item.project, noteable: work_item).tap do |system_note|
      create(:system_note_metadata, note: system_note)
    end
  end

  let_it_be(:system_note_without_metadata) do
    create(:system_note, project: work_item.project, noteable: work_item)
  end

  let_it_be(:user_notes) do
    create_list(:note, 2, project: work_item.project, noteable: work_item).tap do |notes|
      create_list(:award_emoji, 2, name: AwardEmoji::THUMBS_UP, awardable: notes[0])
      create_list(:award_emoji, 2, name: AwardEmoji::THUMBS_UP, awardable: notes[1])
    end
  end

  let(:params) { {} }

  subject(:callback) do
    described_class.new(
      work_item: work_item, target_work_item: target_work_item, current_user: current_user, params: params
    )
  end

  describe '#after_save_commit' do
    context 'when target work item does not have notes widget' do
      before do
        allow(target_work_item).to receive(:get_widget).with(:notes).and_return(false)
      end

      it 'does not copy notes' do
        expect(::LabelLink).not_to receive(:insert_all)
        expect(::Note).not_to receive(:insert_all).and_call_original
        expect(::SystemNoteMetadata).not_to receive(:upsert_all).and_call_original
        expect(::AwardEmoji).not_to receive(:insert_all).and_call_original

        expect { callback.after_save_commit }.not_to change { ::Note.count }
      end
    end

    context 'when target work item has notes widget' do
      it 'copies notes from work_item to target_work_item', :aggregate_failures do
        expect(::Note).to receive(:insert_all).and_call_original
        expect(::SystemNoteMetadata).to receive(:insert_all).and_call_original
        expect(::AwardEmoji).to receive(:insert_all).and_call_original

        expected_notes_details = work_item.notes.pluck(:note, :discussion_id)

        # 4 notes are copied to the target work item: 2 system notes and 2 user notes
        # 2 system notes had also description version metadata
        # 2 user notes notes had also description version metadata
        expect { callback.after_save_commit }.to change { ::Note.count }.by(5).and(
          change { ::SystemNoteMetadata.count }.by(2)).and(
            change { ::DescriptionVersion.count }.by(1)).and(
              change { ::AwardEmoji.count }.by(4)).and(
                change { ::ResourceLabelEvent.count }.by(1)).and(
                  change { ::ResourceMilestoneEvent.count }.by(1)).and(
                    change { ::ResourceStateEvent.count }.by(1))

        notes_details = target_work_item.reload.notes.pluck(:note, :discussion_id)
        expect(notes_details).to match_array(expected_notes_details)
      end
    end
  end

  describe '#post_move_cleanup' do
    it 'removes original work item notes' do
      expect { callback.post_move_cleanup }.to change { work_item.reload.notes.count }.from(5).to(0).and(
        change { SystemNoteMetadata.count }.by(-2)).and(change { AwardEmoji.count }.by(-4))
    end
  end
end
