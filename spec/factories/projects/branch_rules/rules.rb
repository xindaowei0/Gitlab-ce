# frozen_string_literal: true

FactoryBot.define do
  factory :projects_branch_rules_rule, class: 'Projects::BranchRules::Rule' do
    project
    protected_branch { association :protected_branch, project: project }
  end
end
