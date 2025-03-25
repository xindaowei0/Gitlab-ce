# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::BranchRules::Rule, type: :model, feature_category: :source_code_management do
  it_behaves_like 'projects squash option'

  describe 'Associations' do
    it { is_expected.to belong_to(:protected_branch).optional(true) }
    it { is_expected.to belong_to(:project).optional(false) }
  end
end
