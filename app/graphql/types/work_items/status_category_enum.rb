# frozen_string_literal: true

module Types
  module WorkItems
    class StatusCategoryEnum < Types::BaseEnum
      graphql_name 'WorkItemStatusCategoryEnum'
      description 'Category of the work item status'

      ::WorkItems::Statuses::SharedConstants::CATEGORIES.each_key do |name|
        value name.to_s.upcase, value: name.to_s, description: "#{name.to_s.humanize} status category"
      end
    end
  end
end
