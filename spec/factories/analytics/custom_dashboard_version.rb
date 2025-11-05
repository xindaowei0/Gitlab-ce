# frozen_string_literal: true

FactoryBot.define do
  factory :custom_dashboard_version, class: 'Analytics::CustomDashboardVersion' do
    association :custom_dashboard
    version_number { 1 }
    config { { 'example' => 'value' } }
  end
end
