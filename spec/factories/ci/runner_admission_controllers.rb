# frozen_string_literal: true

FactoryBot.define do
  factory :ci_runner_admission_controller, class: 'Ci::RunnerAdmissionController' do
    description { "Controller for managing runner admissions" }
  end
end
