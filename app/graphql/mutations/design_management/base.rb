# frozen_string_literal: true

module Mutations
  module DesignManagement
    class Base < ::Mutations::BaseMutation
      include Mutations::ResolvesIssuable

      argument :project_path, GraphQL::Types::ID,
        required: false,
        description: "Project where the issue is to upload designs for."

      argument :iid, GraphQL::Types::ID, # rubocop:disable Graphql/IDType -- Legacy argument using ID type kept for backwards compatibility
        required: false,
        description: "IID of the issue to modify designs for."

      argument :work_item_id, Types::GlobalIDType[WorkItem],
        required: false,
        description: 'ID of the work item.'

      def ready?(**args)
        unless args.slice(:project_path, :work_item_id).one?
          raise Gitlab::Graphql::Errors::ArgumentError, 'must contain projectPath or workItemId.'
        end

        if args.slice(:project_path, :iid).one?
          raise Gitlab::Graphql::Errors::ArgumentError, 'must contain both projectPath and iid.'
        end

        super
      end

      private

      def find_object(project_path:, iid:, work_item_id:)
        if work_item_id
          GitlabSchema.find_by_gid(work_item_id)
        else
          resolve_issuable(type: :issue, parent_path: project_path, iid: iid)
        end
      end
    end
  end
end
