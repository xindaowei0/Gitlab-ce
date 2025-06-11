# frozen_string_literal: true

# rubocop: disable Graphql/AuthorizeTypes -- because ComplianceFrameworkType is, and should only be, accessible via ProjectType

module Types
  module AuditEvents
    class ProjectAuditEventType < Types::BaseObject
      graphql_name 'AuditEvent'
      description 'Audit event for a project.'

      field :id, GraphQL::Types::ID,
        null: false,
        description: 'Audit event ID.'

      field :author, Types::UserType,
        null: true,
        description: 'Audit event author.'

      field :created_at, Types::TimeType,
        null: true,
        description: 'Timestamp of when the audit event was created.'

      field :event_name, GraphQL::Types::String,
        null: false,
        description: 'The name of the audit event.'

      field :details, GraphQL::Types::JSON,
        null: true,
        description: 'Additional details about the audit event.'

      field :target_id, GraphQL::Types::Int,
        null: false,
        description: 'The ID of the target entity affected by the audit event.'

      field :target_type, GraphQL::Types::String,
        null: false,
        description: 'The type of the target entity affected by the audit event.'

      field :target_details, GraphQL::Types::String,
        null: true,
        description: 'Additional details about the target entity.'

    end
  end
end
# rubocop: enable Graphql/AuthorizeTypes
