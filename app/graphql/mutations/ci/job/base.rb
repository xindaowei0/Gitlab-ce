# frozen_string_literal: true

module Mutations
  module Ci
    module Job
      class Base < BaseMutation
        JobID = ::Types::GlobalIDType[::Ci::Processable]

        argument :id, JobID,
          required: true,
          description: 'ID of the job to mutate.'

        def find_object(id:)
          GlobalID::Locator.locate(id)
        end
      end
    end
  end
end
