# frozen_string_literal: true

FactoryBot.define do
  factory :notification, class: 'Users::Notification' do
    user
    subject { FFaker::Lorem.sentence }
    body { FFaker::Lorem.sentences(2) }

    trait :read do
      read { true }
    end
  end
end
