# frozen_string_literal: true

module Types
  module Namespaces
    module MarkdownPaths
      class GroupNamespaceMarkdownPathsType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        graphql_name 'GroupNamespaceMarkdownPaths'
        implements ::Types::Namespaces::MarkdownPaths

        alias_method :group, :object

        NEW_WORK_ITEM_IID = 'new-work-item-iid'

        def uploads_path
          ::Gitlab::Routing.url_helpers.group_uploads_path(group)
        end

        def markdown_preview_path(iid: nil)
          ::Gitlab::Routing.url_helpers.group_preview_markdown_path(group, target_type: 'WorkItem', target_id: iid)
        end

        def autocomplete_sources_path(autocomplete_type:, iid: nil, work_item_type_id: nil)
          params = build_autocomplete_params(iid: iid, work_item_type_id: work_item_type_id)

          case autocomplete_type
          when 'members'
            ::Gitlab::Routing.url_helpers.members_group_autocomplete_sources_path(group, params)
          when 'issues'
            ::Gitlab::Routing.url_helpers.issues_group_autocomplete_sources_path(group, params)
          when 'merge_requests'
            ::Gitlab::Routing.url_helpers.merge_requests_group_autocomplete_sources_path(group, params)
          when 'labels'
            ::Gitlab::Routing.url_helpers.labels_group_autocomplete_sources_path(group, params)
          when 'milestones'
            ::Gitlab::Routing.url_helpers.milestones_group_autocomplete_sources_path(group, params)
          when 'commands'
            ::Gitlab::Routing.url_helpers.commands_group_autocomplete_sources_path(group, params)
          end
        end

        private

        def build_autocomplete_params(iid:, work_item_type_id:)
          params = { type: 'WorkItem' }

          if new_work_item?(iid) && work_item_type_id
            params[:work_item_type_id] = extract_id_from_gid(work_item_type_id)
          elsif iid
            params[:type_id] = iid
          end

          params
        end

        def extract_id_from_gid(gid)
          return unless gid.to_s.start_with?('gid://gitlab/')

          gid.to_s.split('/').last
        end

        def new_work_item?(iid)
          iid == NEW_WORK_ITEM_IID
        end
      end
    end
  end
end

::Types::Namespaces::MarkdownPaths::GroupNamespaceMarkdownPathsType.prepend_mod
