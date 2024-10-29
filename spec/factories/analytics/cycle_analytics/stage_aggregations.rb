# frozen_string_literal: true

FactoryBot.define do
  factory :cycle_analytics_stage_aggregation, class: 'Analytics::CycleAnalytics::StageAggregation' do
    namespace { association(:group, :with_organization) }

    enabled { true }

    trait :disabled do
      enabled { false }
    end

    trait :enabled do
      enabled { true }
    end
  end
end
