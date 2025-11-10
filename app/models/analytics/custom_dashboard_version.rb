# frozen_string_literal: true

module Analytics
  class CustomDashboardVersion < ApplicationRecord
    self.table_name = 'custom_dashboard_versions'

    belongs_to :custom_dashboard

    validates :version_number, presence: true, numericality: { only_integer: true, greater_than: 0 }
    validates :config, presence: true
    validates :config, json_schema: { filename: 'custom_dashboard_config', size_limit: 64.kilobytes }
    validate  :config_must_be_json_object
    validates :custom_dashboard, presence: true

    private

    def config_must_be_json_object
      errors.add(:config, 'must be a JSON object') unless config.is_a?(Hash)
    end
  end
end
