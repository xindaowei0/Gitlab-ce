# frozen_string_literal: true

module Gitlab
  module Backup
    module Cli
      module Configuration
        module FieldDefinitions
          module ClassMethods
            def field_definitions
              @field_definitions ||= defined?(super) ? super.dup : {}
            end
          end
        end
      end
    end
  end
end
