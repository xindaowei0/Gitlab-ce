# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::DataSync::Widgets::Designs, feature_category: :team_planning do
  let_it_be(:current_user) { create(:user) }
  let_it_be_with_reload(:work_item) { create(:work_item) }
  let_it_be_with_reload(:target_work_item) { create(:work_item) }
  let_it_be(:design) { create(:design, :with_versions, issue: work_item) }

  let(:params) { { operation: :move } }

  subject(:callback) do
    described_class.new(
      work_item: work_item, target_work_item: target_work_item, current_user: current_user, params: params
    )
  end

  describe '#after_save_commit' do
    context 'when target work item has designs widget' do
      it 'calls the copy design queue service' do
        expect(DesignManagement::CopyDesignCollection::QueueService).to receive(:new).with(
          current_user,
          work_item,
          target_work_item
        ).and_call_original

        callback.after_save_commit
      end

      context "when the queue service returns an error" do
        let(:error_message) { "Error message" }
        let(:service) { instance_double(DesignManagement::CopyDesignCollection::QueueService) }
        let(:error_response) { instance_double(ServiceResponse, error?: true, message: error_message) }

        it 'logs the error message' do
          allow(DesignManagement::CopyDesignCollection::QueueService).to receive(:new).and_return(service)
          allow(service).to receive(:execute).and_return(error_response)

          expect(::Gitlab::AppLogger).to receive(:error).with(error_message)

          callback.after_save_commit
        end
      end
    end

    context "when work item is not an issue" do
      let_it_be(:work_item) { create(:work_item, :epic) }

      it 'does not call the CopyDesignCollection::QueueService' do
        expect(DesignManagement::CopyDesignCollection::QueueService).not_to receive(:new)

        callback.after_save_commit
      end
    end

    context 'when target work item does not have designs widget' do
      before do
        allow(target_work_item).to receive(:get_widget).with(:designs).and_return(false)
      end

      it 'does not call the CopyDesignCollection::QueueService' do
        expect(DesignManagement::CopyDesignCollection::QueueService).not_to receive(:new)

        callback.after_save_commit
      end
    end

    context "when work_item does not have designs" do
      before do
        work_item.designs.delete_all
      end

      it 'does not call the CopyDesignCollection::QueueService' do
        expect(DesignManagement::CopyDesignCollection::QueueService).not_to receive(:new)

        callback.after_save_commit
      end
    end
  end

  # describe '#post_move_cleanup' do
  #   it "deletes all the original work item designs records" do
  #   end
  # end
end
