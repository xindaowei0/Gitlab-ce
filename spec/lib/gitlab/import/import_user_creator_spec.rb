# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Import::ImportUserCreator, feature_category: :importers do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }

  subject(:service) { described_class.new(user, group) }

  before_all do
    group.add_owner(user)
  end

  it 'creates import user' do
    user = service.execute

    expect(user.user_type).to eq('import_user')
    expect(user.provisioned_by_group).to eq(group)
  end

  it 'does not make user billable' do
    user = service.execute

    expect(group.billed_user_ids[:user_ids].to_a).not_to include(user.id)
  end

  context 'when import user already exists' do
    it 'returns existing import user' do
      user = service.execute

      expect(user.user_type).to eq('import_user')

      user2 = service.execute

      expect(user.id).to eq(user2.id)
    end
  end

  context 'when provided portable is a subgroup' do
    it 'creates import user on root group level' do
      subgroup = create(:group, parent: group)
      subgroup.add_owner(user)

      import_user = described_class.new(user, subgroup).execute

      expect(import_user.provisioned_by_group).to eq(group)
    end
  end

  context 'when provided portable is a project' do
    it 'creates import user on root group level' do
      project = create(:project, group: group)
      project.add_owner(user)

      import_user = described_class.new(user, project).execute

      expect(import_user.provisioned_by_group).to eq(group)
    end
  end

  context 'when user could not be persisted' do
    it 'returns an error' do
      allow_next_instance_of(User) do |user|
        allow(user).to receive(:save).and_return(false)
      end

      expect { service.execute }.to raise_error Gitlab::Import::ImportUserCreator::UserCreationError
    end
  end

  context 'when portable has no group root ancestor' do
    it 'returns an error' do
      project = create(:project, creator: user)

      expect { described_class.new(user, project).execute }
        .to raise_error Gitlab::Import::ImportUserCreator::NoRootGroupError
    end
  end

  context 'when user has no permission to create an import user' do
    it 'returns an error' do
      group = create(:group)

      expect { described_class.new(user, group).execute }
        .to raise_error Gitlab::Import::ImportUserCreator::PermissionError
    end
  end
end
