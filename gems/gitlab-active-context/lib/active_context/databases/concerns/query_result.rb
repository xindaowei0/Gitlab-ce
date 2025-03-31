# frozen_string_literal: true

module ActiveContext
  module Databases
    module Concerns
      module QueryResult
        include Enumerable

        attr_reader :authorized, :unauthorized, :user

        def initialize(result:, collection:, user:)
          @result = result
          @collection = collection
          @user = user
          @authorized, @unauthorized = collection.redact_unauthorized_results!(self)
        end

        def ids
          each.pluck('ref_id')
        end

        def each
          raise NotImplementedError
        end

        private

        attr_reader :result, :collection
      end
    end
  end
end
