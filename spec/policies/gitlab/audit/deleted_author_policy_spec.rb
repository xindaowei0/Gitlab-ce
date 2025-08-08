# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Audit::DeletedAuthorPolicy, feature_category: :compliance_management do
  let(:deleted_author) { Gitlab::Audit::DeletedAuthor.new(id: 123, name: 'Deleted User') }
  let(:user) { build(:user) }
  let(:admin) { build(:admin) }

  subject { described_class.new(user, deleted_author) }

  describe 'read_user' do
    it { is_expected.to be_allowed(:read_user) }

    context 'when user is admin' do
      subject { described_class.new(admin, deleted_author) }

      it { is_expected.to be_allowed(:read_user) }
    end

    context 'when user is nil' do
      subject { described_class.new(nil, deleted_author) }

      it { is_expected.to be_allowed(:read_user) }
    end
  end
end
