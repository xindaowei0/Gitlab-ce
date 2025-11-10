# frozen_string_literal: true

module Search
  class CustomDashboardSearchData < ApplicationRecord
    self.table_name = 'custom_dashboard_search_data'

    belongs_to :custom_dashboard,
      class_name: 'Analytics::CustomDashboard',
      inverse_of: :search_data,
      optional: false

    validates :name, presence: true
    validates :description, presence: true
  end
end
