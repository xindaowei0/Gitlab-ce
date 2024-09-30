# frozen_string_literal: true

RSpec.shared_context 'for projects fixtures' do
  # `base_project_fields` is used to override `project_fields` in EE
  def base_project_fields
    '__typename id fullPath archived nameWithNamespace organizationEditPath webUrl topics forksCount avatarUrl ' \
      'starCount visibility openMergeRequestsCount openIssuesCount descriptionHtml createdAt updatedAt ' \
      'mergeRequestsAccessLevel { stringValue } issuesAccessLevel { stringValue } forkingAccessLevel { stringValue } ' \
      'userPermissions { removeProject viewEditPage } maxAccessLevel { integerValue }'
  end

  # Overridden in EE
  def project_fields
    base_project_fields
  end

  def build_user_projects_graphql_query(project_tab)
    "query { currentUser { id #{project_tab} { nodes { #{project_fields} } } } }"
  end

  def build_projects_graphql_query(filters)
    "query { projects(#{filters}) { nodes { #{project_fields} } } }"
  end
end
