# frozen_string_literal: true

FactoryBot.define do
  factory :job_environment, class: 'Environments::Job' do
    project
    environment { association :environment, project: project }
    pipeline { association :ci_pipeline, project: project }

    trait :build do
      build { association :ci_build, pipeline: pipeline }
      bridge { nil }
    end

    trait :bridge do
      bridge { association :ci_bridge, pipeline: pipeline }
      build { nil }
    end

    trait :with_deployment do
      deployment { association :deployment, project: project, environment: environment }
    end
  end
end
