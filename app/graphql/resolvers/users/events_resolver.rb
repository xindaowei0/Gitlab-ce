# frozen_string_literal: true

module Resolvers
  module Users
    class EventsResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource

      type Types::EventType.connection_type, null: true

      argument :scope, Types::Users::EventScopeEnum,
        required: false,
        description: 'Scope to be filtered.'

      argument :type, Types::Users::EventTargetEnum,
        required: false,
        description: 'Type to be filtered.',
        default_value: EventFilter::ALL

      before_connection_authorization do |nodes, current_user|
        Preloaders::UserMaxAccessLevelInProjectsPreloader.new(
          nodes.filter_map(&:project),
          current_user
        ).execute
      end

      def event_scope(scope)
        case scope
        when 'personal'
          current_user
        when 'starred_projects'
          ProjectsFinder.new(current_user: current_user, params: { starred: true }).execute
        when 'all_projects'
          current_user.authorized_projects
        when 'followed_users'
          current_user.followees
        else
          raise "Unknown event scope: #{scope}"
        end
      end

      def event_filter(type)
        EventFilter.new(type)
      end

      def resolve(**args)
        return unless current_user.present?

        scope = args[:scope]
        type = args[:type]
        last = args[:last] || 20

        if scope == "starred_projects" || scope == "all_projects"
          project_events(type, scope, last)
        else
          user_events(type, scope, last)
        end
      end

      private

      def project_events(type, scope, last)
        EventCollection
          .new(event_scope(scope), offset: last, filter: event_filter(type))
          .to_a
          .map(&:present)
      end

      def user_events(type, scope, last)
        UserRecentEventsFinder.new(current_user, event_scope(scope), event_filter(type), { limit: last }).execute
      end
    end
  end
end
