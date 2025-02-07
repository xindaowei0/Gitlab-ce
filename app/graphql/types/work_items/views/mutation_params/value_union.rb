# frozen_string_literal: true

module Types
  module WorkItems
    module Views
      module MutationParams
        class ValueUnion < GraphQL::Schema::Union
          def self.resolve_type(object, context)

            if object[:type] == "label"
              return UpdateLabelParamsType
            end

            if object[:type] == "state"
              return UpdateStateParamsType
            end
          end

          possible_types(UpdateLabelParamsType, UpdateStateParamsType)
        end
      end
    end
  end
end

