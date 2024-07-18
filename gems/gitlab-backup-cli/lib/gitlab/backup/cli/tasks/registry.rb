# frozen_string_literal: true

module Gitlab
  module Backup
    module Cli
      module Tasks
        class Registry < Task
          def self.id = 'registry'

          def enabled = Gitlab.config.registry.enabled

          def human_name = _('container registry images')

          def destination_path = 'registry.tar.gz'

          def object_storage?
            !options.container_registry_bucket.nil?
          end

          def config
            Gitlab::Backup::Cli::SourceContext.new.storage_config('object_store').tap do |config|
              config.object_store.remote_directory = options.container_registry_bucket
            end
          end

          private

          def target
            check_object_storage(::Backup::Targets::Files.new(nil, storage_path, options: options))
          end

          def storage_path = context.registry_path
        end
      end
    end
  end
end
