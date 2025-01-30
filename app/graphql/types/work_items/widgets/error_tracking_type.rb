# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      # Disabling widget level authorization as it might be too granular
      # and we already authorize the parent work item
      # rubocop:disable Graphql/AuthorizeTypes -- reason above
      class ErrorTrackingType < BaseObject
        graphql_name 'WorkItemWidgetErrorTracking'
        description 'Represents the error tracking widget'

        include Rails.application.routes.url_helpers

        implements ::Types::WorkItems::WidgetInterface

        field :issue_id, GraphQL::Types::BigInt, null: true,
          description: 'Error tracking issue id.', method: :sentry_issue_identifier

        field :stack_trace_path, GraphQL::Types::String, null: true,
          description: "Error tracking issue's stack trace path."

        field :integrated_error_tracking_enabled, GraphQL::Types::Boolean, null: true,
          description: 'Indicates if integrated error tracking is enabled.'

        def stack_trace_path
          return unless object.sentry_issue

          opts = [project, object.sentry_issue_identifier, { format: :json }]

          stack_trace_project_error_tracking_index_path(*opts)
        end

        def integrated_error_tracking_enabled
          ::Feature.enabled?(:integrated_error_tracking, project) && integrated_client_enabled?(project)
        end

        private

        def project
          @project ||= object.work_item.project
        end

        def integrated_client_enabled?(project)
          setting ||= project.error_tracking_setting ||
            project.build_error_tracking_setting

          setting.integrated_enabled?
        end
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
