# frozen_string_literal: true

module Types
  module Namespaces
    module UrlLinks
      class ProjectNamespaceLinksType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        implements ::Types::Namespaces::UrlLinks

        def epics_list
          return unless group

          Gitlab::Routing.url_helpers.group_epics_path(group)
        end

        def group_issues
          return unless group

          Gitlab::Routing.url_helpers.issues_group_path(group)
        end

        def issues_list
          Gitlab::Routing.url_helpers.project_issues_path(project)
        end

        def labels_fetch
          Gitlab::Routing.url_helpers.project_labels_path(project)
        end

        def labels_manage
          Gitlab::Routing.url_helpers.project_labels_path(project)
        end

        def new_project
          Gitlab::Routing.url_helpers.new_project_path(project.namespace)
        end

        def report_abuse
          Gitlab::Routing.url_helpers.help_page_path('user/report_abuse.md')
        end

        private

        def project
          @project ||= object.project
        end

        def group
          @group ||= project.group
        end
      end
    end
  end
end
