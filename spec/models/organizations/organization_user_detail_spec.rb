# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Organizations::OrganizationUserDetail, type: :model, feature_category: :cell do
  describe 'associations' do
    it { is_expected.to belong_to(:organization).inverse_of(:organization_user_details).required }
    it { is_expected.to belong_to(:user).inverse_of(:organization_user_details).required }
  end

  describe 'validations' do
    subject { build(:organization_user_detail) }

    it { is_expected.to validate_presence_of(:username) }
    it { is_expected.to validate_presence_of(:display_name) }
    it { is_expected.to validate_uniqueness_of(:username).scoped_to(:organization_id) }
  end

  describe 'scopes' do
    let_it_be(:organization_user_detail) { create(:organization_user_detail) }

    describe '.for_references' do
      it 'includes related records' do
        instance = nil

        ActiveRecord::QueryRecorder.new(skip_cached: false) do
          instance = described_class.for_references.where(id: organization_user_detail.id).first
        end

        experiment = ActiveRecord::QueryRecorder.new(skip_cached: false) do
          expect(instance.user).to be_a(User)
          expect(instance.organization).to be_a(Organizations::Organization)
        end

        expect(experiment.count).to eq(0)
      end
    end

    describe '.for_organization' do
      it 'scopes query to organization' do
        expect(described_class.for_organization(organization_user_detail.organization).count).to eq(1)
        expect(described_class.for_organization(99999).count).to eq(0)
      end
    end

    describe '.with_usernames' do
      it 'locates all users within argument' do
        username = organization_user_detail.username
        expect(described_class.with_usernames('fakeusername', username).count).to eq(1)
      end

      it 'matches usernames case-insensitively' do
        username = organization_user_detail.username
        expect(described_class.with_usernames('fakeusername', username.upcase).count).to eq(1)
      end

      it 'returns none when no arguments / nil arguments passed' do
        expect(described_class.with_usernames.count).to eq(0)
        expect(described_class.with_usernames(nil).count).to eq(0)
      end
    end

    describe 'Referable methods' do
      describe 'reference_prefix' do
        subject(:reference_prefix) { described_class.new.reference_prefix }

        it { is_expected.to eq('@') }
      end

      describe 'reference_pattern' do
        subject(:reference_pattern) { described_class.new.reference_pattern }

        it 'matches @username patterns' do
          expect(reference_pattern).to be_a(Regexp)

          expect(reference_pattern.match?('@username')).to be true
          expect(reference_pattern.match?('@user.name')).to be true
          expect(reference_pattern.match?('@user-name')).to be true
          expect(reference_pattern.match?('@-name')).to be false
          expect(reference_pattern.match?('user@name')).to be false
        end
      end

      describe 'to_reference' do
        subject(:to_reference) { described_class.new(username: username).to_reference }

        let(:username) { 'test_user_name' }

        it { is_expected.to eq('@test_user_name') }
      end
    end
  end
end
