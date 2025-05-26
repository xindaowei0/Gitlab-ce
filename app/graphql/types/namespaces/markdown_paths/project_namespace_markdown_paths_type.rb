# frozen_string_literal: true

module Types
  module Namespaces
    module MarkdownPaths
      class ProjectNamespaceMarkdownPathsType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        graphql_name 'ProjectNamespaceMarkdownPaths'
        implements ::Types::Namespaces::MarkdownPaths

        NEW_WORK_ITEM_IID = 'new-work-item-iid'

        def uploads_path
          ::Gitlab::Routing.url_helpers.project_uploads_path(project)
        end

        def markdown_preview_path(iid: nil)
          ::Gitlab::Routing.url_helpers.project_preview_markdown_path(project, target_type: 'WorkItem', target_id: iid)
        end

        def autocomplete_sources_path(autocomplete_type:, iid: nil, work_item_type_id: nil)
          params = build_autocomplete_params(iid: iid, work_item_type_id: work_item_type_id)

          case autocomplete_type
          when 'members'
            ::Gitlab::Routing.url_helpers.members_project_autocomplete_sources_path(project, params)
          when 'issues'
            ::Gitlab::Routing.url_helpers.issues_project_autocomplete_sources_path(project, params)
          when 'merge_requests'
            ::Gitlab::Routing.url_helpers.merge_requests_project_autocomplete_sources_path(project,
              params)
          when 'labels'
            ::Gitlab::Routing.url_helpers.labels_project_autocomplete_sources_path(project, params)
          when 'milestones'
            ::Gitlab::Routing.url_helpers.milestones_project_autocomplete_sources_path(project, params)
          when 'commands'
            ::Gitlab::Routing.url_helpers.commands_project_autocomplete_sources_path(project, params)
          when 'snippets'
            ::Gitlab::Routing.url_helpers.snippets_project_autocomplete_sources_path(project, params)
          when 'contacts'
            ::Gitlab::Routing.url_helpers.contacts_project_autocomplete_sources_path(project, params)
          when 'wikis'
            ::Gitlab::Routing.url_helpers.wikis_project_autocomplete_sources_path(project, params)
          end
        end

        private

        def project
          @project ||= object.project
        end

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

::Types::Namespaces::MarkdownPaths::ProjectNamespaceMarkdownPathsType.prepend_mod
