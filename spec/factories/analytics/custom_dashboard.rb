# frozen_string_literal: true

FactoryBot.define do
  factory :custom_dashboard, class: 'Analytics::CustomDashboard' do
    name { "Test Dashboard" }
    config { { widgets: [] } }
    created_by { association(:user) }
    namespace
    project { nil }
    association :organization, factory: :organization, strategy: :build
  end
end
