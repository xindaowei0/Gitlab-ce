# frozen_string_literal: true

module Types
  module Namespaces
    # This inteface sets [authorize: :read_group] (field-level authorization via
    # GroupBaseField) for all defined fields to ensure implementing types don't
    # expose inherited fields without proper authorization.
    #
    # Implementing types can opt-out from this field-level auth and use
    # type-level auth by re-defining the field without the authorize argument.
    # For example, GroupType uses :read_group type-level auth and redefines all
    # fields in this interface to opt-out while GroupMinimalAccessType uses
    # :read_group_metadata type-level auth to expose a set of defined fields and
    # leaves inherited fields it does not want to expose to use field-level auth
    # using :read_group.
    module GroupInterface
      include BaseInterface
      prepend Gitlab::Graphql::MarkdownField

      graphql_name 'GroupInterface'

      connection_type_class Types::CountableConnectionType

      # rubocop:disable Layout/LineLength -- otherwise description is creating unnecessary newlines.
      description 'Returns either a "Group" type for users with :read_group permission, or a "GroupMinimalAccess" type for users with only :read_group_metadata permission.'
      # rubocop:enable Layout/LineLength

      field_class GroupBaseField

      field :auto_devops_enabled,
        type: GraphQL::Types::Boolean,
        description: 'Indicates whether Auto DevOps is enabled for all projects within the group.'
      field :avatar_url,
        type: GraphQL::Types::String,
        description: 'Avatar URL of the group.'
      field :boards,
        Types::BoardType.connection_type,
        description: 'Boards of the group.',
        max_page_size: 2000,
        resolver: Resolvers::BoardsResolver
      field :container_repositories,
        Types::ContainerRegistry::ContainerRepositoryType.connection_type,
        description: 'Container repositories of the group.',
        resolver: Resolvers::ContainerRepositoriesResolver,
        authorize: :read_container_image
      field :container_repositories_count,
        type: GraphQL::Types::Int,
        description: 'Number of container repositories in the group.'
      field :created_at, Types::TimeType,
        description: 'Timestamp of the group creation.'
      field :custom_emoji,
        type: Types::CustomEmojiType.connection_type,
        resolver: Resolvers::CustomEmojiResolver,
        description: 'Custom emoji in this namespace.'
      field :dependency_proxy_blob_count,
        GraphQL::Types::Int,
        description: 'Number of dependency proxy blobs cached in the group.'
      field :dependency_proxy_setting,
        Types::DependencyProxy::GroupSettingType,
        description: 'Dependency Proxy settings for the group.'
      field :dependency_proxy_total_size,
        GraphQL::Types::String,
        description: 'Total size of the dependency proxy cached images.'
      field :dependency_proxy_manifests,
        Types::DependencyProxy::ManifestType.connection_type,
        description: 'Dependency Proxy manifests.'
      field :dependency_proxy_blobs,
        Types::DependencyProxy::BlobType.connection_type,
        description: 'Dependency Proxy blobs.'
      field :dependency_proxy_image_count,
        GraphQL::Types::Int,
        description: 'Number of dependency proxy images cached in the group.'
      field :dependency_proxy_image_prefix,
        GraphQL::Types::String,
        description: 'Prefix for pulling images when using the dependency proxy.'
      field :dependency_proxy_image_ttl_policy,
        Types::DependencyProxy::ImageTtlGroupPolicyType,
        description: 'Dependency proxy TTL policy for the group.'
      field :dependency_proxy_total_size_in_bytes,
        GraphQL::Types::Int,
        deprecated: { reason: 'Use `dependencyProxyTotalSizeBytes`', milestone: '16.1' },
        description: 'Total size of the dependency proxy cached images in bytes.'
      field :dependency_proxy_total_size_bytes,
        GraphQL::Types::BigInt,
        description: 'Total size of the dependency proxy cached images in bytes, encoded as a string.'
      field :descendant_groups, Types::GroupType.connection_type,
        description: 'List of descendant groups of the group.'
      field :group_members_count,
        GraphQL::Types::Int,
        description: 'Count of direct members of the group.'
      field :projects_count,
        GraphQL::Types::Int,
        description: 'Count of direct projects in the group.'
      field :organizations, Types::CustomerRelations::OrganizationType.connection_type,
        description: "Find organizations of the group."
      field :organization_state_counts,
        Types::CustomerRelations::OrganizationStateCountsType,
        description: 'Counts of organizations by status for the group.'
      field :contacts, Types::CustomerRelations::ContactType.connection_type,
        description: "Find contacts of the group."
      field :releases,
        Types::ReleaseType.connection_type,
        description: 'Releases belonging to projects in the group.'
      field :work_items, Types::WorkItemType.connection_type,
        description: 'Work items that belong to the namespace.'
      field :contact_state_counts,
        Types::CustomerRelations::ContactStateCountsType,
        description: 'Counts of contacts by state for the group.'
      field :work_item_types, Types::WorkItems::TypeType.connection_type,
        description: 'Work item types available to the group.'
      field :pipeline_analytics, Types::Ci::AnalyticsType,
        description: 'Pipeline analytics.'
      field :work_item_state_counts,
        Types::WorkItemStateCountsType,
        description: 'Counts of work items by state for the namespace.'
      field :autocomplete_users, [::Types::Users::AutocompletedUserType],
        description: 'Search users for autocompletion.'
      field :lock_math_rendering_limits_enabled,
        GraphQL::Types::Boolean,
        description: 'Indicates if math rendering limits are locked for all descendant groups.'
      field :math_rendering_limits_enabled,
        GraphQL::Types::Boolean,
        description: 'Indicates if math rendering limits are used for the group.'

      field :is_linked_to_subscription,
        GraphQL::Types::Boolean,
        description: 'Indicates if group is linked to a subscription.'

      field :cluster_agents,
        ::Types::Clusters::AgentType.connection_type,
        description: 'Cluster agents associated with projects in the group and its subgroups.'

      field :archived, GraphQL::Types::Boolean,
        description: 'Indicates the archived status of the group.'

      field :marked_for_deletion, GraphQL::Types::Boolean,
        description: 'Indicates if group or any ancestor is scheduled to be deleted.'

      field :marked_for_deletion_on, ::Types::TimeType,
        description: 'Date when group was scheduled to be deleted.'

      field :permanent_deletion_date, GraphQL::Types::String,
        description: "For groups pending deletion, returns the group's scheduled deletion date. " \
          'For groups not pending deletion, returns a theoretical date based on current settings ' \
          'if marked for deletion today.'

      field :is_self_deletion_in_progress, GraphQL::Types::Boolean,
        description: 'Indicates if group deletion is in progress.'

      field :is_self_deletion_scheduled, GraphQL::Types::Boolean,
        description: 'Indicates if group deletion is scheduled.'

      field :project_statistics, Types::Namespaces::ProjectStatisticsType,
        description: 'Statistics of the projects in the group. Only available from [Query.groups](#querygroups).'

      field :ci_variables,
        Types::Ci::GroupVariableType.connection_type,
        description: "List of the group's CI/CD variables."
      field :descendant_groups_count,
        GraphQL::Types::Int,
        description: 'Count of direct descendant groups of the group.'
      field :emails_disabled,
        type: GraphQL::Types::Boolean,
        description: 'Indicates if a group has email notifications disabled.'
      field :emails_enabled,
        type: GraphQL::Types::Boolean,
        description: 'Indicates if a group has email notifications enabled.'
      field :environment_scopes,
        Types::Ci::GroupEnvironmentScopeType.connection_type,
        description: 'Environment scopes of the group.',
        authorize: :admin_cicd_variables,
        resolver: Resolvers::GroupEnvironmentScopesResolver
      field :full_name, GraphQL::Types::String,
        description: 'Full name of the group.'
      field :full_path, GraphQL::Types::ID,
        description: 'Full path of the group.'
      field :group_members,
        description: 'A membership of a user within this group.',
        resolver: Resolvers::GroupMembersResolver
      field :id, GraphQL::Types::ID,
        description: 'ID of the group.'
      field :issues,
        Types::IssueType.connection_type,
        description: 'Issues for projects in this group.',
        resolver: Resolvers::GroupIssuesResolver
      field :max_access_level, Types::AccessLevelType,
        description: 'Maximum access level of the current user in the group.'
      field :mentions_disabled,
        type: GraphQL::Types::Boolean,
        description: 'Indicates if a group is disabled from getting mentioned.'
      field :merge_requests,
        Types::MergeRequestType.connection_type,
        description: 'Merge requests for projects in this group.',
        resolver: Resolvers::GroupMergeRequestsResolver
      field :milestones,
        description: 'Milestones of the group.',
        extras: [:lookahead],
        resolver: Resolvers::GroupMilestonesResolver
      field :name, GraphQL::Types::String,
        description: 'Name of the group.'
      field :organization_edit_path, GraphQL::Types::String,
        description: 'Path for editing group at the organization level.',
        experiment: { milestone: '17.1' }
      field :packages,
        description: 'Packages of the group. This field can only be resolved for one group in any single request.',
        resolver: Resolvers::GroupPackagesResolver
      field :parent,
        type: GroupType,
        description: 'Parent group.'
      field :projects, Types::ProjectType.connection_type,
        description: 'Projects within this namespace. ' \
          'Returns projects from the parent group if namespace is project.',
        resolver: ::Resolvers::NamespaceProjectsResolver
      field :project_creation_level,
        type: GraphQL::Types::String,
        method: :project_creation_level_str,
        description: 'Permission level required to create projects in the group.'
      field :recent_issue_boards,
        Types::BoardType.connection_type,
        description: 'List of recently visited boards of the group. Maximum size is 4.',
        resolver: Resolvers::RecentBoardsResolver
      field :require_two_factor_authentication,
        type: GraphQL::Types::Boolean,
        description: 'Indicates if all users in the group are required to set up two-factor authentication.'
      field :share_with_group_lock,
        type: GraphQL::Types::Boolean,
        description: 'Indicates if sharing a project with another group within the group is prevented.'
      field :subgroup_creation_level,
        type: GraphQL::Types::String,
        method: :subgroup_creation_level_str,
        description: 'Permission level required to create subgroups within the group.'
      field :timelogs, ::Types::TimelogType.connection_type,
        description: 'Time logged on issues and merge requests in the group and its subgroups.'
      field :two_factor_grace_period,
        type: GraphQL::Types::Int,
        description: 'Time before two-factor authentication is enforced.'
      field :updated_at, Types::TimeType,
        description: 'Timestamp of when the group was last updated.'
      field :user_permissions, Types::PermissionTypes::Group,
        description: 'Permissions for the current user on the group.',
        method: :itself
      field :web_url,
        type: GraphQL::Types::String,
        description: 'Web URL of the group.'

      field :cross_project_pipeline_available,
        GraphQL::Types::Boolean,
        resolver_method: :cross_project_pipeline_available?,
        description: 'Indicates if the cross_project_pipeline feature is available for the namespace.'

      field :description, GraphQL::Types::String,
        scopes: [:api, :read_api, :ai_workflows],
        description: 'Description of the namespace.'

      field :lfs_enabled,
        GraphQL::Types::Boolean,
        method: :lfs_enabled?,
        description: 'Indicates if Large File Storage (LFS) is enabled for namespace.'
      field :merge_requests_enabled,
        GraphQL::Types::Boolean,
        description: 'Indicates if merge requests are enabled for the namespace.',
        experiment: { milestone: '18.3' }
      field :request_access_enabled,
        GraphQL::Types::Boolean,
        description: 'Indicates if users can request access to namespace.'

      field :path, GraphQL::Types::String,
        description: 'Path of the namespace.'

      field :visibility, GraphQL::Types::String,
        description: 'Visibility of the namespace.'

      field :root_storage_statistics, Types::RootStorageStatisticsType,
        description: 'Aggregated storage statistics of the namespace. Only available for root namespaces.'

      field :package_settings,
        Types::Namespace::PackageSettingsType,
        description: 'Package settings for the namespace.'

      field :ci_cd_settings,
        Types::Ci::NamespaceSettingsType,
        experiment: { milestone: '17.9' },
        description: 'Namespace CI/CD settings for the namespace.',
        method: :namespace_settings

      field :shared_runners_setting,
        Types::Namespace::SharedRunnersSettingEnum,
        description: "Shared runners availability for the namespace and its descendants."

      field :timelog_categories,
        Types::TimeTracking::TimelogCategoryType.connection_type,
        description: "Timelog categories for the namespace.",
        experiment: { milestone: '15.3' }

      field :achievements,
        Types::Achievements::AchievementType.connection_type,
        experiment: { milestone: '15.8' },
        description: "Achievements for the namespace. " \
          "Returns `null` if the `achievements` feature flag is disabled.",
        extras: [:lookahead],
        resolver: ::Resolvers::Achievements::AchievementsResolver

      field :achievements_path, GraphQL::Types::String,
        experiment: { milestone: '17.0' },
        description: "Path for the namespace's achievements. " \
          "Returns `null` if the namespace is not a group, or the `achievements` feature flag is disabled."

      field :pages_deployments, Types::PagesDeploymentType.connection_type,
        resolver: Resolvers::PagesDeploymentsResolver,
        connection: true,
        description: "List of the namespaces's Pages Deployments."

      field :import_source_users, Import::SourceUserType.connection_type,
        experiment: { milestone: '17.2' },
        resolver: Resolvers::Import::SourceUsersResolver,
        description: 'Import source users of the namespace. This field can only be resolved for one namespace in any ' \
          'single request.' do
        extension(::Gitlab::Graphql::Limit::FieldCallCount, limit: 1)
      end

      field :sidebar,
        Types::Namespaces::SidebarType,
        description: 'Data needed to render the sidebar for the namespace.',
        method: :itself,
        experiment: { milestone: '17.6' }

      field :work_item_description_templates,
        Types::WorkItems::DescriptionTemplateType.connection_type,
        resolver: Resolvers::WorkItems::DescriptionTemplatesResolver,
        calls_gitaly: true,
        description: 'Work item description templates available to the namespace.'

      field :link_paths,
        Types::Namespaces::LinkPaths,
        description: 'Namespace relevant paths to create links on the UI.',
        method: :itself,
        experiment: { milestone: '18.1' }

      field :markdown_paths,
        Types::Namespaces::MarkdownPaths,
        description: 'Namespace relevant paths to create markdown links on the UI.',
        method: :itself,
        experiment: { milestone: '18.1' }

      # TODO: Remove once the frontend switches to using available_features.
      # See: https://gitlab.com/gitlab-org/gitlab/-/issues/555803
      field :licensed_features,
        Types::Namespaces::AvailableFeaturesType,
        description: 'Licensed features available on the namespace.',
        method: :itself,
        experiment: { milestone: '18.1' }

      field :available_features,
        Types::Namespaces::AvailableFeaturesType,
        description: 'Features available on the namespace.',
        method: :itself,
        experiment: { milestone: '18.3' }

      markdown_field :description_html, &:namespace_details

      def self.resolve_type(_object, _context)
        ::Types::GroupType
      end
    end
  end
end

Types::Namespaces::GroupInterface.prepend_mod
