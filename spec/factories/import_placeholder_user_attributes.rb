# frozen_string_literal: true

FactoryBot.define do
  factory :import_placeholder_user_attribute, class: 'Import::PlaceholderUserAttribute' do
    placeholder_user factory: [:user, :placeholder]
    marked_for_deletion { false }
    deletion_attempts { 0 }
    last_deletion_attempt_at { nil }

    trait :marked_for_deletion do
      marked_for_deletion { true }
    end

    trait :with_deletion_attempts do
      deletion_attempts { 2 }
      last_deletion_attempt_at { Time.current }
    end
  end
end
