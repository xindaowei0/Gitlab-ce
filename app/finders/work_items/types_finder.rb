# frozen_string_literal: true

module WorkItems
  class TypesFinder
    def initialize(container:)
      @container = container
    end

    def filter(name: nil)
      container
        .work_item_types
        .then { |scope| by_name(scope, name) }
        .then { |scope| order(scope) }
    end

    private

    attr_reader :container

    def by_name(scope, name)
      return scope if name.blank?

      scope.by_type(name)
    end

    def order(scope)
      scope.order_by_name_asc
    end
  end
end
