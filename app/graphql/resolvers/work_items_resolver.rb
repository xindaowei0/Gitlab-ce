# frozen_string_literal: true

module Resolvers
  class WorkItemsResolver < BaseResolver
    prepend ::WorkItems::LookAheadPreloads
    include SearchArguments
    include ::WorkItems::SharedFilterArguments

    argument :iid,
      GraphQL::Types::String,
      required: false,
      description: 'IID of the work item. For example, "1".'
    argument :sort,
      Types::WorkItemSortEnum,
      description: 'Sort work items by criteria.',
      required: false,
      default_value: :created_desc

    argument :exclude_children_of,
      Types::WorkItemIdType,
      description: 'Exclude given work item children.',
      required: false

    type Types::WorkItemType.connection_type, null: true

    def resolve_with_lookahead(**args)
      return WorkItem.none if resource_parent.nil?

      Gitlab::Graphql::Loaders::IssuableLoader.new(
        resource_parent,
        finder(prepare_finder_params(args))
      ).batching_find_all { |q| apply_lookahead(q) }
    end

    private

    def finder(args)
      ::WorkItems::WorkItemsFinder.new(current_user, args)
    end

    def prepare_finder_params(args)
      params = super(args)
      params[:iids] ||= [params.delete(:iid)].compact if params[:iid]
      params[:exclude_children_of] = find_parent_to_exclude_children(params)

      params
    end

    def resource_parent
      # The project could have been loaded in batch by `BatchLoader`.
      # At this point we need the `id` of the project to query for work items, so
      # make sure it's loaded and not `nil` before continuing.
      strong_memoize(:resource_parent) do
        object.respond_to?(:sync) ? object.sync : object
      end
    end

    def find_parent_to_exclude_children(params)
      return if params[:exclude_children_of].blank?

      params[:exclude_children_of].find(only: ::WorkItem)
    rescue ActiveRecord::RecordNotFound
      # noop
    end
  end
end

Resolvers::WorkItemsResolver.prepend_mod
