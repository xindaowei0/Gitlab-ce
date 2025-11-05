# frozen_string_literal: true

FactoryBot.define do
  factory :custom_dashboard, class: 'Analytics::CustomDashboard' do
    name { "Test Dashboard" }
    config { { widgets: [] } }
    created_by { association(:user) }
    namespace
    project { nil }
    association :organization, factory: :organization, strategy: :build
    is_system { false }

    trait :system do
      is_system { true }
    end

    trait :non_system do
      is_system { false }
    end
  end
end
