# frozen_string_literal: true

module Ci
  module JobAnalytics
    class ValidatorService
      attr_reader :select_fields, :aggregations, :sort

      def initialize(select_fields, aggregations, sort)
        @select_fields = select_fields
        @aggregations = aggregations
        @sort = sort
      end

      def execute
        validate_arguments!
      end

      private

      def validate_arguments!
        return ServiceResponse.success unless sort

        field, _ = Types::Ci::JobAnalyticsSortEnum.extract_sort_info(sort)

        return ServiceResponse.success if aggregations.include?(field) || select_fields.include?(field)

        ServiceResponse.error(
          message: "Cannot sort by #{field} without including it in either selectFields or aggregations"
        )
      end
    end
  end
end
