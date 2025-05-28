# frozen_string_literal: true

module Integrations
  class JiraTrackerData < ApplicationRecord
    include BaseDataFields

    attr_encrypted :url, encryption_options
    attr_encrypted :api_url, encryption_options
    attr_encrypted :username, encryption_options
    attr_encrypted :password, encryption_options

    enum :deployment_type, { unknown: 0, server: 1, cloud: 2 }, prefix: :deployment

    # These boolean fields exist as direct columns in the database
    # See migration db/migrate/20250601000001_add_jira_verification_fields_to_jira_tracker_data.rb

    # Ensure nil is converted to false for consistent boolean behavior
    def jira_check_enabled
      !!read_attribute(:jira_check_enabled)
    end

    def jira_exists_check_enabled
      !!read_attribute(:jira_exists_check_enabled)
    end

    def jira_assignee_check_enabled
      !!read_attribute(:jira_assignee_check_enabled)
    end

    def jira_status_check_enabled
      !!read_attribute(:jira_status_check_enabled)
    end

    # Handle jira_allowed_statuses as a comma-separated string in the database
    # but expose it as an array in the application
    def jira_allowed_statuses
      return [] if read_attribute(:jira_allowed_statuses).blank?

      read_attribute(:jira_allowed_statuses).split(',').map(&:strip)
    end

    def jira_allowed_statuses=(value)
      statuses_array = Array(value).map(&:strip).reject(&:blank?).uniq
      write_attribute(:jira_allowed_statuses, statuses_array.join(','))
    end

    def jira_allowed_statuses_as_string
      return '' if jira_allowed_statuses.blank?

      jira_allowed_statuses.join(',')
    end

    def jira_allowed_statuses_as_string=(value)
      self.jira_allowed_statuses = value.to_s.split(',').map(&:strip).reject(&:blank?).uniq
    end
  end
end
