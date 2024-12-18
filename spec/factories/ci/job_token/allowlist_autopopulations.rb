# frozen_string_literal: true

FactoryBot.define do
  factory :ci_job_token_allowlist_autopopulation, class: 'Ci::JobToken::AllowlistAutopopulation' do
    association :project, factory: :project
    association :user, factory: :user
    job_type { :autopopulate }
    status { :created }
    started_at { Time.current }
  end
end
