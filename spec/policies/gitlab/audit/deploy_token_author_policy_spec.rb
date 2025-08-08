# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Audit::DeployTokenAuthorPolicy, feature_category: :compliance_management do
  let(:deploy_token_author) { Gitlab::Audit::DeployTokenAuthor.new(name: 'Deploy Token') }
  let(:user) { build(:user) }

  subject { described_class.new(user, deploy_token_author) }

  describe 'read_user' do
    it { is_expected.to be_allowed(:read_user) }

    context 'when user is nil' do
      subject { described_class.new(nil, deploy_token_author) }

      it { is_expected.to be_allowed(:read_user) }
    end
  end
end
