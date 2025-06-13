# frozen_string_literal: true

module Gitlab
  module Config
    module Entry
      class Validator < SimpleDelegator
        include ActiveModel::Validations
        include Entry::Validators

        def messages
          errors.full_messages.map do |error|
            "#{truncated_location} #{error}".downcase
          end
        end

        private

        def truncated_location
          location_parts = location.split(':')
          return location if location_parts.length <= 1

          # Truncate the last part if it's longer than 50 characters (likely a job name)
          last_part = location_parts.last
          location_parts[-1] = "#{last_part[0..47]}..." if last_part.length > 50

          location_parts.join(':')
        end

        def self.name
          'Validator'
        end
      end
    end
  end
end
