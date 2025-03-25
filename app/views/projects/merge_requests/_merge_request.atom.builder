# frozen_string_literal: true

xml.entry do
  xml.title merge_request.title
  xml.link href: project_merge_request_url(@project, merge_request, host: Gitlab.config.gitlab.url)
  xml.id project_merge_request_url(@project, merge_request, host: Gitlab.config.gitlab.url)
  xml.updated merge_request.updated_at.xmlschema
  xml.summary merge_request.description, type: 'html' if merge_request.description
  xml.category term: merge_request.milestone&.title, label: 'Milestone' if merge_request.milestone
  xml.category term: merge_request.labels.map(&:name).join(','), label: 'Labels' if merge_request.labels.any?
  xml.author do
    xml.name merge_request.assignees.map(&:name).join(', ')
  end
  xml.category term: merge_request.state, label: 'State'
  xml.category term: "#{merge_request.source_branch} → #{merge_request.target_branch}", label: 'Branches'
end
