# frozen_string_literal: true

FactoryBot.define do
  factory :merge_request_reminders, class: 'MergeRequest::Reminder' do
    user
    project
    merge_request
  end
end
