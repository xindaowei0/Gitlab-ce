# frozen_string_literal: true

module Ci
  class RunnerAdmissionController < Ci::ApplicationRecord
    validates :description, length: { maximum: 1024 }

    has_many :tokens,
      class_name: 'Ci::RunnerAdmissionControllerToken',
      inverse_of: :runner_admission_controller
  end
end
