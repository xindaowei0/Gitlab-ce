# frozen_string_literal: true

module Types
  module Namespaces
    module UrlLinks
      class GroupLinksType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        implements ::Types::Namespaces::UrlLinks

        alias_method :group, :object

        def epics_list
          Gitlab::Routing.url_helpers.group_epics_path(group)
        end

        def group_issues
          Gitlab::Routing.url_helpers.issues_group_path(group)
        end

        def issues_list
          Gitlab::Routing.url_helpers.issues_group_path(group)
        end

        def labels_fetch
          Gitlab::Routing.url_helpers.group_labels_path(group)
        end

        def labels_manage
          Gitlab::Routing.url_helpers.group_labels_path(group)
        end

        def new_project
          Gitlab::Routing.url_helpers.new_project_path(group)
        end

        def report_abuse
          Gitlab::Routing.url_helpers.help_page_path('user/report_abuse.md')
        end
      end
    end
  end
end
