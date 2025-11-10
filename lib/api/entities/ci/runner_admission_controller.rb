# frozen_string_literal: true

module API
  module Entities
    module Ci
      class RunnerAdmissionController < Grape::Entity
        expose :id, documentation: { type: 'integer', example: 1 }
        expose :description, documentation: { type: 'string', example: 'Controller for managing runner admissions' }
        expose :created_at, documentation: { type: 'dateTime' }
        expose :updated_at, documentation: { type: 'dateTime' }
      end
    end
  end
end
