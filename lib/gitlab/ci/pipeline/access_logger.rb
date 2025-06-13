# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      class AccessLogger
        include ::Gitlab::Utils::StrongMemoize

        PROVISIONAL_ARCHIVE_VALUE = 30.days

        def initialize(pipeline:, destination: Gitlab::AppJsonLogger)
          @pipeline = pipeline
          @destination = destination
        end

        def observe
          return unless enabled?
          return unless ::Gitlab::Runtime.puma?
          return unless valid?

          observe_prometheus

          log_access_entry if pipeline.archived? || pipeline_will_be_archived?
        end

        private

        attr_reader :pipeline, :destination

        delegate :project, to: :pipeline

        def enabled?
          ::Gitlab::SafeRequestStore.fetch(:age_metric_enabled) do
            ::Feature.enabled?(:ci_pipeline_age_histogram, project, type: :ops)
          end
        end
        strong_memoize_attr :enabled?

        def valid?
          pipeline.persisted? &&
            pipeline.has_attribute?(:created_at) &&
            pipeline.created_at.present?
        end

        def observe_prometheus
          ::Gitlab::Ci::Pipeline::Metrics
            .pipeline_age_histogram
            .observe({}, age_in_minutes)
        end

        def age_in_minutes
          (Time.current - pipeline.created_at).ceil / 60
        end

        def log_access_entry
          Gitlab::ApplicationContext.with_context(project: project) do
            attributes = Gitlab::ApplicationContext.current.merge(
              class: self.class.name.to_s,
              project_id: project.id,
              pipeline_id: pipeline.id,
              pipeline_age: age_in_minutes,
              archived: pipeline.archived?
            )

            attributes.stringify_keys!
            destination.info(attributes)
          end
        end

        def pipeline_will_be_archived?
          pipeline.created_at.before?(PROVISIONAL_ARCHIVE_VALUE.ago)
        end
      end
    end
  end
end
