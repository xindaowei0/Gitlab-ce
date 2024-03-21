# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Approval, feature_category: :code_review_workflow do
  context 'presence validation' do
    it { is_expected.to validate_presence_of(:merge_request_id) }
    it { is_expected.to validate_presence_of(:user_id) }
  end

  context 'uniqueness validation' do
    let!(:existing_record) { create(:approval) }

    it { is_expected.to validate_uniqueness_of(:user_id).scoped_to([:merge_request_id]) }
  end

  describe '.with_invalid_patch_id_sha' do
    let(:patch_id_sha) { 'def456' }
    let!(:approval_1) { create(:approval, patch_id_sha: 'abc123') }
    let!(:approval_2) { create(:approval, patch_id_sha: nil) }
    let!(:approval_3) { create(:approval, patch_id_sha: patch_id_sha) }

    it 'returns approvals with patch_id_sha not matching specified patch_id_sha' do
      expect(described_class.with_invalid_patch_id_sha(patch_id_sha))
        .to match_array([approval_1, approval_2])
    end
  end

  context 'on create' do
    let_it_be(:merge_request) { create(:merge_request) }
    let_it_be(:user) { create(:user) }

    it 'calls MergeRequests::UpdateReviewerStateService' do
      expect_next_instance_of(
        ::MergeRequests::UpdateReviewerStateService,
        project: merge_request.project, current_user: user
      ) do |service|
        expect(service).to receive(:execute).with(merge_request, :approved)
      end

      create(:approval, merge_request: merge_request, user: user)
    end
  end

  context 'on destroy' do
    let_it_be(:merge_request) { create(:merge_request) }
    let_it_be(:user) { create(:user) }
    let_it_be(:approval) { create(:approval, merge_request: merge_request, user: user) }

    it 'calls MergeRequests::UpdateReviewerStateService' do
      expect_next_instance_of(
        ::MergeRequests::UpdateReviewerStateService,
        project: merge_request.project, current_user: user
      ) do |service|
        expect(service).to receive(:execute).with(merge_request, :unapproved)
      end

      approval.destroy!
    end
  end
end
