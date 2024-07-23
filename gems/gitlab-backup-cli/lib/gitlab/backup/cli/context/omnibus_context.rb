# frozen_string_literal: true

module Gitlab
  module Backup
    module Cli
      module Context
        class OmnibusContext < SourceContext
          OMNIBUS_CONFIG_ENV = 'GITLAB_BACKUP_CLI_CONFIG_FILE'

          # Is the tool running in an Omnibus installation?
          #
          # @return [Boolean]
          def self.available?
            ENV.key?(OMNIBUS_CONFIG_ENV) && omnibus_config_file.exist?
          end

          private

          # @return [Pathname|Nillable]
          def omnibus_config_file
            Pathname(ENV.fetch(OMNIBUS_CONFIG_ENV))
          end
        end
      end
    end
  end
end
