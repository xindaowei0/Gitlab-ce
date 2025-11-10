# frozen_string_literal: true

FactoryBot.define do
  factory :ci_runner_admission_controller_token, class: 'Ci::RunnerAdmissionControllerToken' do
    association :runner_admission_controller, factory: :ci_runner_admission_controller

    description { "Token for runner admission controller" }
    token_digest { Digest::SHA256.hexdigest(SecureRandom.hex(32)) }
  end
end
