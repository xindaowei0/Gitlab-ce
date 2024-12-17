# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::DataSync::Widgets::Hierarchy, feature_category: :team_planning do
  let_it_be(:current_user) { create(:user) }
  let_it_be(:work_item) { create(:work_item) }
  let_it_be(:parent) { create(:work_item, :epic) }
  let_it_be(:parent_link) { create(:parent_link, work_item: work_item, work_item_parent: parent) }

  let_it_be(:target_work_item) { create(:work_item) }

  let(:params) { {} }

  subject(:callback) do
    described_class.new(
      work_item: work_item, target_work_item: target_work_item, current_user: current_user, params: params
    )
  end

  describe '#after_save_commit' do
    context "when the work item does not have the parent widget" do
      before do
        allow(target_work_item).to receive(:get_widget).with(:hierarchy).and_return(false)
      end

      it "does not copy the parent" do
        expect { callback.after_save_commit }.not_to change { target_work_item.parent_link }
      end
    end

    context "when the parent is nil" do
      before do
        work_item.parent_link.destroy!
      end

      it "does not copy the parent" do
        expect { callback.after_save_commit }.not_to change { target_work_item.parent_link }
      end
    end

    it "copies the parent to the target_work_item" do
      expect { callback.after_save_commit }.to change { target_work_item.reload.work_item_parent }.from(nil).to(parent)
    end
  end

  describe '#post_move_cleanup' do
    it 'is defined and can be called' do
      expect { callback.post_move_cleanup }.not_to raise_error
    end

    it "clears the parent for the original work_item" do
      expect { callback.post_move_cleanup }.to change { work_item.reload.work_item_parent }.from(parent).to(nil)
    end
  end
end
