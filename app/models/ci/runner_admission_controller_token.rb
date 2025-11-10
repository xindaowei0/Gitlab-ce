# frozen_string_literal: true

module Ci
  class RunnerAdmissionControllerToken < Ci::ApplicationRecord
    belongs_to :runner_admission_controller,
      class_name: 'Ci::RunnerAdmissionController',
      inverse_of: :tokens

    validates :token_digest, presence: true, length: { maximum: 255 }
    validates :description, length: { maximum: 1024 }
  end
end
