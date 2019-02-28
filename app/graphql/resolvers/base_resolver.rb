# frozen_string_literal: true

module Resolvers
  class BaseResolver < GraphQL::Schema::Resolver
    def self.single
      @single ||= Class.new(self) {
        def resolve(**args)
          super.first
        end
      }
    end
  end
end
