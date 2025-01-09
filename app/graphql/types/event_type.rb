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

    field :target, Types::Users::EventTargetType,
      description: 'The target of the event',
      calls_gitaly: true,
      null: true

    def author
      Gitlab::Graphql::Loaders::BatchModelLoader.new(User, object.author_id).find
    end

    def target
      target_entity
    end

    def target_entity
      return unless object.target_type

      Gitlab::Graphql::Loaders::BatchModelLoader.new(target_type_class, object.target_id).find
    end

    private

    def target_type_class
      return unless object.target_type

      object.target_type.safe_constantize
    end
  end
end
