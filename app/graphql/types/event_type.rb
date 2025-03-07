# frozen_string_literal: true

module Types
  class EventType < BaseObject
    graphql_name 'Event'
    description 'Representing an event'

    present_using EventPresenter

    authorize :read_event

    field :id, GraphQL::Types::ID,
      description: 'ID of the event.',
      null: false

    field :author, Types::UserType,
      description: 'Author of this event.',
      null: false

    field :action, Types::EventActionEnum,
      description: 'Action of the event.',
      null: false

    field :created_at, Types::TimeType,
      description: 'When this event was created.',
      null: false

    field :updated_at, Types::TimeType,
      description: 'When this event was updated.',
      null: false

    field :project, Types::ProjectType,
      description: 'Project of this event.',
      null: true

    field :target, Types::Users::EventTargetType,
      description: 'The target of the event',
      calls_gitaly: true

    def author
      Gitlab::Graphql::Loaders::BatchModelLoader.new(User, object.author_id).find
    end

    def project
      Gitlab::Graphql::Loaders::BatchModelLoader.new(Project, object.project_id).find
    end

    def target
      # Push events do not have target_type or target_id fields, but instead stores the information
      # in a PushEventPayload object. Try to fetch the payload if the action is a push one.
      return object.push_event_payload if object.push_action?

      # If it's not a push action but we still don't have target info, bail
      return unless object.target_type && object.target_id

      Gitlab::Graphql::Loaders::BatchModelLoader.new(target_type_class, object.target_id).find
    end

    private

    def target_type_class
      return unless object.target_type

      klass = object.target_type.safe_constantize
      klass.is_a?(Class) ? klass : nil
    end

    def preloads
      {
        events: [:push_event_payloads]
      }
    end
  end
end
