# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Members::ApproveInviteService, :aggregate_failures, feature_category: :groups_and_projects do
  let(:user) { create(:user, email: 'user1@example.com') }
  let(:member) { create(:project_member, :invited, invite_email: user.email) }

  let(:service) { described_class.new(user, member: member) }

  subject(:result) { service.execute }

  describe '#execute' do
    context 'with different user and member emails' do
      let(:member) { create(:project_member, :invited, invite_email: 'user2@example.com') }

      it 'returns an error response' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to eq('The invitation could not be accepted.')
      end

      it 'does not connect the member and the user' do
        expect { result }.not_to change { member.user }
      end

      it 'does not publish an event' do
        expect(Gitlab::EventStore).not_to receive(:publish)

        result
      end
    end

    context 'with failing acceptation' do
      before do
        allow(member).to receive(:accept_invite!).with(user).and_return(false)
      end

      it 'returns an error response' do
        expect(result[:status]).to eq(:error)
        expect(result[:message]).to eq('The invitation could not be accepted.')
      end

      it 'does not connect the member and the user' do
        expect { result }.not_to change { member.user }
      end

      it 'does not publish an event' do
        expect(Gitlab::EventStore).not_to receive(:publish)

        result
      end
    end

    context 'with successful acceptation' do
      let(:event) { Members::ApprovedInviteEvent }
      let(:data) do
        {
          source_id: member.source_id,
          source_type: member.source_type,
          user_ids: [user.id],
          member_ids: [member.id]
        }
      end

      it 'returns a success response' do
        expect(result[:status]).to eq :success
      end

      it 'connects the member and the user' do
        expect { result }.to change { member.user }.from(nil).to(user)
      end

      it 'publishes an event' do
        allow(Members::ApprovedInviteEvent)
          .to receive(:new)
          .with(data: data)
          .and_return(event)
        expect(Gitlab::EventStore).to receive(:publish).with(event)

        result
      end
    end
  end
end
