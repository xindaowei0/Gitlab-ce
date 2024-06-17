# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::AgnosticTokenRevocationService, feature_category: :system_access do
  let_it_be(:group) { create(:group) }
  let_it_be(:owner) { create(:user) }
  let_it_be(:maintainer) { create(:user) }
  let_it_be(:user) { create(:user) }

  before_all do
    group.add_owner(owner)
    group.add_maintainer(maintainer)
  end

  describe '#initialize' do
    it 'accepts a group, user, and plaintext' do
      result = described_class.new(group, owner, 'plaintext')
      expect(result).to be_a(described_class)
    end

    context 'when ff disabled for group' do
      before do
        Feature.disable(:group_agnostic_token_revocation, group)
      end

      it 'raises argument error' do
        expect do
          described_class.new(group, owner, 'plaintext')
        end.to raise_error(ArgumentError)
      end
    end

    it 'raises when group is a subgroup' do
      group = build(:group, :nested)
      expect do
        described_class.new(group, owner, 'plaintext')
      end.to raise_error(ArgumentError)
    end

    it 'raises if user is maintainer' do
      expect do
        described_class.new(group, maintainer, 'plaintext')
      end.to raise_error(Gitlab::Access::AccessDeniedError)
    end

    it 'raises if user is not a member' do
      expect do
        described_class.new(group, user, 'plaintext')
      end.to raise_error(Gitlab::Access::AccessDeniedError)
    end
  end

  shared_examples_for 'a successfully revoked token' do
    it { expect(result.success?).to be(true), result.message }

    it 'revokes the token' do
      result
      expect(token.reload.revoked?).to be true
    end

    it 'returns the token in the payload' do
      result
      expect(result.payload[:token]).to eq(token)
    end

    it 'returns the token class in the payload' do
      result
      expect(result.payload[:type]).to be type
    end
  end

  shared_examples_for 'revokes with audit trail' do
    context 'when auditing is licensed' do
      before do
        stub_licensed_features(admin_audit_log: true, audit_events: true, extended_audit_events: true)
      end

      it 'creates an audit event' do
        expect { result }.to change { AuditEvent.count }.by(1)
        expect(AuditEvent.last.details[:revocation_source]).to eq(:group_token_revocation_service)
      end
    end
  end

  shared_examples_for 'an unsuccessfully revoked token' do
    it { expect(result.success?).to be false }

    it 'does not revoke the token' do
      result
      expect(token.reload.revoked?).to be false
    end
  end

  describe '#execute' do
    subject(:result) { service.execute }

    let_it_be(:member) { create(:user, guest_of: group) }

    let(:service) { described_class.new(group, owner, token.token) }

    context 'with a personal access token' do
      let(:type) { 'PersonalAccessToken' }

      context 'when it can access the group' do
        let_it_be(:token) { create(:personal_access_token, user: member) }

        it_behaves_like 'a successfully revoked token'
        it_behaves_like 'revokes with audit trail'
      end

      context 'when it can access a sub group' do
        let_it_be(:subgroup) { create(:group, parent: group) }
        let_it_be(:member) { create(:user, guest_of: group) }
        let_it_be(:token) { create(:personal_access_token, user: member) }

        it_behaves_like 'a successfully revoked token'
        it_behaves_like 'revokes with audit trail'
      end

      context 'when it can access a group\'s project' do
        let_it_be(:project) { create(:project, group: group) }
        let_it_be(:member) { create(:user, :project_bot, guest_of: project) }
        let_it_be(:token) { create(:personal_access_token, user: member) }

        it_behaves_like 'a successfully revoked token'
        it_behaves_like 'revokes with audit trail'
      end

      context 'when it belongs to a member with no relation to the group' do
        let_it_be(:token) { create(:personal_access_token, user: user) }

        it_behaves_like 'an unsuccessfully revoked token'
      end

      context 'when it belongs to a member of multiple groups' do
        let_it_be(:group_b) { create(:group) }
        let_it_be(:member) { create(:user, guest_of: [group, group_b]) }
        let_it_be(:token) { create(:personal_access_token, user: member) }

        it_behaves_like 'a successfully revoked token'
        it_behaves_like 'revokes with audit trail'
      end

      context 'with an already revoked personal access token that can access the group' do
        let(:token) { create(:personal_access_token, user: member, revoked: true) }

        it_behaves_like 'a successfully revoked token'

        context 'when auditing is licensed' do
          before do
            stub_licensed_features(admin_audit_log: true, audit_events: true, extended_audit_events: true)
          end

          it 'does not create an audit event' do
            expect { result }.to change { AuditEvent.count }.by(0)
          end
        end
      end

      context 'with an already expired token' do
        let(:token) { create(:personal_access_token, :expired, user: member) }

        it_behaves_like 'an unsuccessfully revoked token'
      end

      context 'with an already expired and revoked token' do
        let(:token) { create(:personal_access_token, :expired, revoked: true, user: member) }

        it_behaves_like 'a successfully revoked token'

        context 'when auditing is licensed' do
          before do
            stub_licensed_features(admin_audit_log: true, audit_events: true, extended_audit_events: true)
          end

          it 'does not create an audit event' do
            expect { result }.to change { AuditEvent.count }.by(0)
          end
        end
      end
    end

    context 'with a group deploy token' do
      let(:type) { 'DeployToken' }

      let_it_be(:subgroup) { create(:group, parent: group) }

      context 'when it can access the group' do
        let_it_be(:token) { create(:group_deploy_token, group: group).deploy_token }

        it_behaves_like 'a successfully revoked token'
      end

      context 'when it can access a subgroup' do
        let_it_be(:token) { create(:group_deploy_token, group: subgroup).deploy_token }

        it_behaves_like 'a successfully revoked token'
      end

      context 'when it belongs to another group' do
        let_it_be(:token) { create(:group_deploy_token).deploy_token }

        it_behaves_like 'an unsuccessfully revoked token'
      end

      context 'when it belongs to a project' do
        let_it_be(:token) { create(:project_deploy_token).deploy_token }

        it_behaves_like 'an unsuccessfully revoked token'
      end
    end

    context 'with an unsupported token type' do
      let(:token) { create(:oauth_access_token) }

      it_behaves_like 'an unsuccessfully revoked token'
    end

    context 'with a token that does not exist' do
      let(:token) { 'glpat-abc123' }
      let(:service) { described_class.new(group, owner, token) }

      it { expect(result.success?).to be false }
    end
  end
end
