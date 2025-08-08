# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Audit::DeployKeyAuthorPolicy, feature_category: :compliance_management do
  let(:deploy_key_author) { Gitlab::Audit::DeployKeyAuthor.new(name: 'Deploy Key') }
  let(:user) { build(:user) }

  subject { described_class.new(user, deploy_key_author) }

  describe 'read_user' do
    it { is_expected.to be_allowed(:read_user) }

    context 'when user is nil' do
      subject { described_class.new(nil, deploy_key_author) }

      it { is_expected.to be_allowed(:read_user) }
    end
  end
end
