# frozen_string_literal: true

module Mutations
  module WorkItems
    class Create < BaseMutation
      graphql_name 'WorkItemCreate'

      include Mutations::SpamProtection
      include FindsNamespace
      include Mutations::WorkItems::SharedArguments
      include Mutations::WorkItems::Widgetable

      description "Creates a work item."

      authorize :create_work_item

      MUTUALLY_EXCLUSIVE_ARGUMENTS_ERROR = 'Please provide either projectPath or namespacePath argument, but not both.'
      DISABLED_FF_ERROR = 'create_group_level_work_items feature flag is disabled. Only project paths allowed.'

      argument :crm_contacts_widget,
        ::Types::WorkItems::Widgets::CrmContactsCreateInputType,
        required: false,
        description: 'Input for CRM contacts widget.'
      argument :description,
        GraphQL::Types::String,
        required: false,
        description: copy_field_description(Types::WorkItemType, :description),
        deprecated: { milestone: '16.9', reason: 'use description widget instead' }
      argument :discussion_to_resolve_id,
        GraphQL::Types::String,
        required: false,
        description: 'ID of a discussion to resolve. Also provide `merge_request_id_to_resolve_discussions_of`.'
      argument :hierarchy_widget,
        ::Types::WorkItems::Widgets::HierarchyCreateInputType,
        required: false,
        description: 'Input for hierarchy widget.'
      argument :labels_widget,
        ::Types::WorkItems::Widgets::LabelsCreateInputType,
        required: false,
        description: 'Input for labels widget.'
      argument :linked_items_widget,
        ::Types::WorkItems::Widgets::LinkedItemsCreateInputType,
        required: false,
        description: 'Input for linked items widget.'
      argument :merge_request_id_to_resolve_discussions_of,
        ::Types::GlobalIDType[::MergeRequest],
        required: false,
        description:
          'Global ID of a merge request for which discussions will be resolved when the work item is created.'
      argument :namespace_path,
        GraphQL::Types::ID,
        required: false,
        description: 'Full path of the namespace(project or group) the work item is created in.'
      argument :project_path,
        GraphQL::Types::ID,
        required: false,
        description: 'Full path of the project the work item is associated with.',
        deprecated: {
          reason: 'Please use namespacePath instead. That will cover for both projects and groups',
          milestone: '15.10'
        }
      argument :start_and_due_date_widget,
        ::Types::WorkItems::Widgets::StartAndDueDateUpdateInputType,
        required: false,
        description: 'Input for start and due date widget.'
      argument :title,
        GraphQL::Types::String,
        required: true,
        description: copy_field_description(Types::WorkItemType, :title)
      argument :work_item_type_id,
        ::Types::GlobalIDType[::WorkItems::Type],
        required: true,
        description: 'Global ID of a work item type.'

      field :work_item,
        ::Types::WorkItemType,
        null: true,
        description: 'Created work item.'

      field :resolved_discussions_message,
        GraphQL::Types::String,
        null: true,
        description: 'Confirmation message for discussions that were resolved when creating a work item.'

      def ready?(**args)
        if args.slice(:project_path, :namespace_path)&.length != 1
          raise Gitlab::Graphql::Errors::ArgumentError, MUTUALLY_EXCLUSIVE_ARGUMENTS_ERROR
        end

        if args[:discussion_to_resolve_id].present? && args[:merge_request_id_to_resolve_discussions_of].blank?
          raise Gitlab::Graphql::Errors::ArgumentError,
            _('to resolve a discussion please also provide the `merge_request_id_to_resolve_discussions_of` argument')
        end

        super
      end

      def resolve(project_path: nil, namespace_path: nil, **attributes)
        container_path = project_path || namespace_path
        container = authorized_find!(container_path)
        params = params_with_work_item_type(attributes).merge(author_id: current_user.id)
        params = params_with_resolve_discussion_params(params)
        type = params[:work_item_type]
        raise_resource_not_available_error! unless type

        check_feature_available!(container, type, params)
        widget_params = extract_widget_params!(type, params, container)

        create_service = ::WorkItems::CreateService.new(
          container: container,
          current_user: current_user,
          params: params,
          widget_params: widget_params
        )
        create_result = create_service.execute

        check_spam_action_response!(create_result[:work_item]) if create_result[:work_item]

        {
          work_item: create_result.success? ? create_result[:work_item] : nil,
          resolved_discussions_message: create_result.success? ? resolved_discussions_message(create_service) : nil,
          errors: create_result.errors
        }
      end

      private

      def check_feature_available!(container, type, params)
        return unless container.is_a?(::Group)

        if params[:merge_request_to_resolve_discussions]
          raise Gitlab::Graphql::Errors::ArgumentError,
            _('only project level work items can be created to resolve merge request discussions')
        end

        return if ::WorkItems::Type.allowed_group_level_types(container).include?(type.base_type)

        raise_feature_not_available_error!(type)
      end

      def params_with_resolve_discussion_params(attributes)
        merge_request_id_to_resolve_discussions_of = attributes.delete(:merge_request_id_to_resolve_discussions_of)
        discussion_to_resolve_id = attributes.delete(:discussion_to_resolve_id)
        return attributes if merge_request_id_to_resolve_discussions_of.blank?

        merge_request_to_resolve_discussions_of = merge_request_id_to_resolve_discussions_of.find
        unless current_user.can?(:resolve_note, merge_request_to_resolve_discussions_of)
          raise_resource_not_available_error!
        end

        attributes[:discussion_to_resolve] = discussion_to_resolve_id if discussion_to_resolve_id.present?
        attributes[:merge_request_to_resolve_discussions] = merge_request_to_resolve_discussions_of
        attributes
      end

      def resolved_discussions_message(create_service)
        return if create_service.discussions_to_resolve.count(&:resolved?) <= 0

        if create_service.discussion_to_resolve_id
          _('Resolved 1 discussion.')
        else
          _('Resolved all discussions.')
        end
      end

      def params_with_work_item_type(attributes)
        work_item_type_id = attributes.delete(:work_item_type_id)&.model_id
        work_item_type = ::WorkItems::Type.find_by_correct_id_with_fallback(work_item_type_id)

        attributes[:work_item_type] = work_item_type

        attributes
      end

      # type is used in overridden EE method
      def raise_feature_not_available_error!(_type)
        raise Gitlab::Graphql::Errors::ArgumentError, DISABLED_FF_ERROR
      end
    end
  end
end

Mutations::WorkItems::Create.prepend_mod
