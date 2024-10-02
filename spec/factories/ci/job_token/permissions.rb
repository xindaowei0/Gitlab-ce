# frozen_string_literal: true

FactoryBot.define do
  factory :ci_job_token_permission, class: 'Ci::JobToken::Permission' do
    association :source_project, factory: :project
    policies { [] }
  end
end
