# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Namespaces::DeletionSchedule, type: :model, feature_category: :groups_and_projects do
  subject(:namespace_deletion_schedule) { build(:namespace_deletion_schedule) }

  describe 'associations' do
    # rubocop:disable Layout/LineLength -- Easier to read when each association is in a single line
    it { is_expected.to belong_to(:namespace) }
    it { is_expected.to belong_to(:deleting_user).class_name('User').with_foreign_key('user_id').inverse_of(:namespace_deletion_schedules) }
    # rubocop:enable Layout/LineLength
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:marked_for_deletion_at) }
  end
end
