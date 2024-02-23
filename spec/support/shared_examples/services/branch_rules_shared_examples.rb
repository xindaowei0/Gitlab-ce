# frozen_string_literal: true

# This example should be passed a block which specifies the ability and policy_target e.g.
#
# it_behaves_like 'authorizable branch rules service' do
#   let(:ability) { :update_branch_rule }
#   let(:policy_target) { branch_rule }
# end
RSpec.shared_examples 'authorizable branch rules service' do
  let(:branch_rule) { instance_double('Projects::BranchRule') }
  let(:user) { instance_double('User') }

  subject(:execute_with_unknown_branch_rule_type) do
    described_class.new(branch_rule, user, {}).execute(skip_authorization: skip_authorization)
  end

  before do
    allow(Ability).to receive(:allowed?).with(user, ability, policy_target).and_return(ability_allowed)
    allow(described_class).to receive(:execute_on_branch_rule)
  end

  context 'when skip_authorization is true' do
    let(:skip_authorization) { true }
    let(:ability_allowed) { false }

    it 'skips authorization and does not raise an error' do
      expect { execute_with_unknown_branch_rule_type }.not_to raise_error
    end
  end

  context 'when skip_authorization is false' do
    let(:skip_authorization) { false }

    context 'when the authorization is granted' do
      let(:ability_allowed) { true }

      it 'does not raise an error' do
        expect { execute_with_unknown_branch_rule_type }.not_to raise_error
      end
    end

    context 'when the authorization is not granted' do
      let(:ability_allowed) { false }

      it 'raises an access denied error' do
        expect { execute_with_unknown_branch_rule_type }.to raise_error(Gitlab::Access::AccessDeniedError)
      end
    end
  end
end

RSpec.shared_examples 'branch rule service with unknown branch rule type' do
  subject(:execute_with_unknown_branch_rule_type) do
    described_class
      .new(instance_double('ProtectedBranch'), instance_double('User'), {})
      .execute(skip_authorization: true)
  end

  it 'returns error' do
    response = execute_with_unknown_branch_rule_type
    expect(response).to be_error
    expect(response.message).to eq('Unknown branch rule type.')
  end
end
