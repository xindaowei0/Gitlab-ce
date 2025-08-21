# frozen_string_literal: true

FactoryBot.define do
  factory :security_project_tracked_context, class: 'Security::ProjectTrackedContext' do
    project
    sequence(:context_name) { |n| "feature-branch-#{n}" }
    context_type { :branch }
    is_default { false }
    tracked { false }

    trait :tracked do
      tracked { true }
    end

    trait :default do
      context_name { 'main' }
      is_default { true }
      tracked { true }
    end

    trait :tag do
      context_type { :tag }
      sequence(:context_name) { |n| "v1.#{n}.0" }
    end
  end
end
