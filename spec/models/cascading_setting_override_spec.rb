# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CascadingSettingOverride, type: :model, feature_category: :groups_and_projects do
  it { is_expected.to belong_to(:namespace) }
  it { is_expected.to belong_to(:project) }
  it { is_expected.to validate_inclusion_of(:key).in_array(%w[duo_features_enabled]) }
end
