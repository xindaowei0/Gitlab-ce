# frozen_string_literal: true

FactoryBot.define do
  factory :ci_job_token_authorization, class: 'Ci::JobToken::Authorization' do
    association :source_project, factory: :project
    association :target_project, factory: :project
  end
end
