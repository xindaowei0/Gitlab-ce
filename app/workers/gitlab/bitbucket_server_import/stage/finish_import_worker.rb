# frozen_string_literal: true

module Gitlab
  module BitbucketServerImport
    module Stage
      class FinishImportWorker # rubocop:disable Scalability/IdempotentWorker
        include StageMethods

        private

        # @param project [Project]
        def import(project)
          placeholder_reference_store = project.placeholder_reference_store

          if placeholder_reference_store&.any?
            ::Import::LoadPlaceholderReferencesWorker.perform_async(
              project.import_type,
              project.import_state.id,
              { current_user_id: project.creator.id }
            )

            return self.class.perform_in(30.seconds, project.id)
          end

          project.after_import

          Gitlab::Import::Metrics.new(:bitbucket_server_importer, project).track_finished_import
        end
      end
    end
  end
end
