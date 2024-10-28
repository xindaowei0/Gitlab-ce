# frozen_string_literal: true

FactoryBot.define do
  factory :ci_runner_tag, class: 'Ci::RunnerTag' do
    runner factory: :ci_runner
    tag factory: :ci_tag

    sharding_key_id { runner.sharding_key_id }
  end
end
