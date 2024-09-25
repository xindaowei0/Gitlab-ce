# frozen_string_literal: true

module Gitlab
  module GithubImport
    module Stage
      class FinishImportWorker # rubocop:disable Scalability/IdempotentWorker
        include ApplicationWorker

        data_consistency :always

        include StageMethods

        # project - An instance of Project.
        def import(_, project)
          @project = project
          project.after_import

          if Feature.enabled?(:github_user_mapping, project.creator) &&
              Feature.enabled?(:importer_user_mapping, project.creator)
            ensure_reference_store_finalized(project)
          end

          report_import_time
        end

        private

        attr_reader :project

        def ensure_reference_store_finalized(project)
          placeholder_reference_store = ::Import::PlaceholderReferences::Store.new(
            import_source: ::Import::SOURCE_GITHUB,
            import_uid: project.import_state.id
          )

          return unless placeholder_reference_store.any?

          ::Import::LoadPlaceholderReferencesWorker.perform_async(
            ::Import::SOURCE_GITHUB,
            project.import_state.id,
            { 'current_user_id' => project.creator.id }
          )

          self.class.perform_in(30.seconds, id)
        end

        def report_import_time
          metrics.track_finished_import

          info(
            project.id,
            message: "GitHub project import finished",
            duration_s: metrics.duration.round(2),
            object_counts: ::Gitlab::GithubImport::ObjectCounter.summary(project)
          )
        end

        def metrics
          @metrics ||= Gitlab::Import::Metrics.new(:github_importer, project)
        end
      end
    end
  end
end
