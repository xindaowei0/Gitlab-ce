# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Projects::BranchRulePolicy, feature_category: :source_code_management do
  let(:user) { create(:user) }
  let(:name) { 'feature' }
  let(:protected_branch) { create(:protected_branch, name: name) }
  let(:project) { protected_branch.project }
  let(:branch_rule) { Projects::BranchRule.new(project, protected_branch) }

  subject { described_class.new(user, branch_rule) }

  context 'as a maintainer' do
    before do
      project.add_maintainer(user)
    end

    it_behaves_like 'allows branch rule crud'
  end

  context 'as a developer' do
    before do
      project.add_developer(user)
    end

    it_behaves_like 'disallows branch rule crud'
  end

  context 'as a guest' do
    before do
      project.add_guest(user)
    end

    it_behaves_like 'disallows branch rule crud'
  end
end
