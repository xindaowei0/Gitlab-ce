# frozen_string_literal: true

require 'spec_helper'

RSpec.describe MergeRequest::DiffCommitUser, feature_category: :git_operations do
  describe 'validations' do
    it 'requires that names are less than 512 characters long' do
      user = build(:merge_request_diff_commit_user, name: 'a' * 1000)
      expect(user).not_to be_valid
    end

    it 'requires that Emails are less than 512 characters long' do
      user = build(:merge_request_diff_commit_user, email: 'a' * 1000)
      expect(user).not_to be_valid
    end

    it 'requires either a name or Email' do
      user = build(:merge_request_diff_commit_user, name: nil, email: nil)
      expect(user).not_to be_valid
    end

    it 'allows setting of just a name' do
      user = build(:merge_request_diff_commit_user, email: nil)
      expect(user).to be_valid
    end

    it 'allows setting of just an Email' do
      user = build(:merge_request_diff_commit_user, name: nil)
      expect(user).to be_valid
    end

    it 'allows setting of both a name and Email' do
      user = build(:merge_request_diff_commit_user)
      expect(user).to be_valid
    end
  end

  describe '.prepare' do
    it 'trims a value to at most 512 characters' do
      expect(described_class.prepare('€' * 1_000)).to eq('€' * 512)
    end

    it 'returns nil if the value is an empty string' do
      expect(described_class.prepare('')).to be_nil
    end
  end

  describe '.find_or_create' do
    let(:organization_id) { 2 }

    it 'creates a new row if none exist' do
      alice = described_class.find_or_create('Alice', 'alice@example.com', organization_id)

      expect(alice.name).to eq('Alice')
      expect(alice.email).to eq('alice@example.com')
      expect(alice.organization_id).to eq(organization_id)
    end

    it 'returns an existing row if one exists' do
      user1 = create(:merge_request_diff_commit_user, organization_id: organization_id)
      user2 = described_class.find_or_create(user1.name, user1.email, organization_id)

      expect(user1).to eq(user2)
    end

    it 'handles concurrent inserts' do
      user = create(:merge_request_diff_commit_user, organization_id: organization_id)

      expect(described_class)
        .to receive(:find_or_create_by!)
        .ordered
        .with(name: user.name, email: user.email, organization_id: organization_id)
        .and_raise(ActiveRecord::RecordNotUnique)

      expect(described_class)
        .to receive(:find_or_create_by!)
        .ordered
        .with(name: user.name, email: user.email, organization_id: organization_id)
        .and_return(user)

      expect(described_class.find_or_create(user.name, user.email, organization_id)).to eq(user)
    end
  end

  describe '.bulk_find_or_create' do
    let(:organization_id) { 2 }

    it 'bulk creates missing rows and reuses existing rows' do
      bob = create(
        :merge_request_diff_commit_user,
        name: 'Bob',
        email: 'bob@example.com',
        organization_id: organization_id
      )

      users = described_class.bulk_find_or_create(
        [%w[Alice alice@example.com], %w[Bob bob@example.com]],
        organization_id
      )
      alice = described_class.find_by(name: 'Alice', organization_id: organization_id)

      expect(users[%w[Alice alice@example.com]]).to eq(alice)
      expect(users[%w[Bob bob@example.com]]).to eq(bob)
      expect(alice.organization_id).to eq(organization_id)
    end

    it 'does not insert any data when all users exist' do
      bob = create(
        :merge_request_diff_commit_user,
        name: 'Bob',
        email: 'bob@example.com',
        organization_id: organization_id
      )

      # Mock to verify insert_all isn't called, but do it before actual method call
      expect(described_class).not_to receive(:insert_all)

      users = described_class.bulk_find_or_create([%w[Bob bob@example.com]], organization_id)
      expect(users[%w[Bob bob@example.com]]).to eq(bob)
    end

    it 'handles concurrently inserted rows' do
      bob = create(
        :merge_request_diff_commit_user,
        name: 'Bob',
        email: 'bob@example.com',
        organization_id: organization_id
      )

      input = [%w[Bob bob@example.com]]

      expect(described_class)
        .to receive(:bulk_find)
        .twice
        .with(input)
        .and_return([], [bob])

      users = described_class.bulk_find_or_create(input, organization_id)

      expect(users[%w[Bob bob@example.com]]).to eq(bob)
    end

    it 'assigns organization_id to all created records' do
      input = [
        %w[Alice alice@example.com],
        %w[Bob bob@example.com],
        %w[Charlie charlie@example.com]
      ]

      users = described_class.bulk_find_or_create(input, organization_id)

      expect(users.values.map(&:organization_id).uniq).to eq([organization_id])
    end
  end
end
