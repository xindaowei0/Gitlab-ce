# frozen_string_literal: true

FactoryBot.define do
  factory :observability_group_o11y_setting, class: 'Observability::GroupO11ySetting' do
    group
    url { 'https://example.com' }
    email { 'test@example.com' }
    password { 'password' }
    secret_key { 'secret_key' }
  end
end
