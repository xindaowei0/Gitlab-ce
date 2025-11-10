# frozen_string_literal: true

module Analytics
  class CustomDashboard < ApplicationRecord
    self.table_name = 'custom_dashboards'

    belongs_to :namespace, optional: true
    belongs_to :project, optional: true
    belongs_to :organization, class_name: 'Organizations::Organization', optional: true

    belongs_to :created_by, class_name: 'User'
    belongs_to :updated_by, class_name: 'User', optional: true

    has_one :search_data,
      class_name: 'Search::CustomDashboardSearchData',
      inverse_of: :custom_dashboard
    has_many :custom_dashboard_versions,
      class_name: 'Analytics::CustomDashboardVersion'

    validates :name, presence: true, length: { maximum: 255 }
    validates :description, length: { maximum: 2048 }, allow_nil: true
    validates :config, presence: true
    validates :config, json_schema: { filename: 'custom_dashboard_config', size_limit: 64.kilobytes }
    validate :config_must_be_json_object

    scope :system_dashboards, -> { where(is_system: true) }
    scope :non_system_dashboards, -> { where(is_system: false) }

    after_update :create_config_version, if: :saved_change_to_config?

    private

    def config_must_be_json_object
      errors.add(:config, 'must be a JSON object') unless config.is_a?(Hash)
    end

    def create_config_version
      last_version = custom_dashboard_versions.order(version_number: :desc).first
      next_version_number = last_version ? last_version.version_number + 1 : 1

      custom_dashboard_versions.create!(
        version_number: next_version_number,
        config: config
      )
    end
  end
end
