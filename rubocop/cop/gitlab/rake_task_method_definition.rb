# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      # Checks for method definitions in rake task files that could cause
      # namespace collisions. Methods defined in rake tasks share the same
      # namespace, and the last loaded definition will override previous ones.
      #
      # @example
      #   # bad
      #   namespace :gitlab do
      #     namespace :elastic do
      #       def task_executor_service
      #         Search::RakeTaskExecutorService.new(logger: stdout_logger)
      #       end
      #     end
      #   end
      #
      #   # bad - making methods private doesn't solve the issue
      #   namespace :gitlab do
      #     namespace :elastic do
      #       private
      #
      #       def task_executor_service
      #         Search::RakeTaskExecutorService.new(logger: stdout_logger)
      #       end
      #     end
      #   end
      #
      #   # good - namespace prefixed method names
      #   namespace :gitlab do
      #     namespace :elastic do
      #       def elastic_task_executor_service
      #         Search::RakeTaskExecutorService.new(logger: stdout_logger)
      #       end
      #     end
      #   end
      #
      #   # better - use a module for isolation
      #   module RakeTask
      #     module Elastic
      #       def self.task_executor_service
      #         Search::RakeTaskExecutorService.new(logger: stdout_logger)
      #       end
      #     end
      #   end
      #
      #   namespace :gitlab do
      #     namespace :elastic do
      #       desc 'GitLab | Elasticsearch | Info'
      #       task info: :environment do
      #         RakeTask::Elastic.task_executor_service.execute(:info)
      #       end
      #     end
      #   end
      class RakeTaskMethodDefinition < RuboCop::Cop::Base
        MSG = 'Methods defined in rake tasks share the same namespace and can cause collisions. ' \
          'Please define it in a module like RakeTask::<Namespace>.'

        def on_def(node)
          return unless in_rake_file?

          # Make sure we're not in a module
          return if inside_module?(node)

          add_offense(node)
        end

        private

        def in_rake_file?
          processed_source.file_path.end_with?('.rake')
        end

        def inside_module?(node)
          parent = node.parent

          while parent
            return true if parent.type == :module

            parent = parent.parent
          end

          false
        end
      end
    end
  end
end
