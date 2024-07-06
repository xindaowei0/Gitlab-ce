# frozen_string_literal: true

FactoryBot.define do
  factory :personal_access_token_advanced_scopes do
    association :personal_access_token
    methods { [] }
    path_regex { 'some_regex_pattern' }

    created_at { Time.current }
    updated_at { Time.current }
  end
end
