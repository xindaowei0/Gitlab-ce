# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Audit::CiRunnerTokenAuthorPolicy, feature_category: :compliance_management do
  let(:ci_runner_token_author) do
    Gitlab::Audit::CiRunnerTokenAuthor.new(entity_type: 'Project', entity_path: 'test/project')
  end

  let(:user) { build(:user) }

  subject { described_class.new(user, ci_runner_token_author) }

  describe 'read_user' do
    it { is_expected.to be_allowed(:read_user) }

    context 'when user is nil' do
      subject { described_class.new(nil, ci_runner_token_author) }

      it { is_expected.to be_allowed(:read_user) }
    end
  end
end
