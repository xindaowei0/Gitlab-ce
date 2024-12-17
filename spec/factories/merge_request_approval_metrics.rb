# frozen_string_literal: true

FactoryBot.define do
  factory :merge_request_approval_metric do
    merge_request
    last_approved_at { Time.current }
  end
end
