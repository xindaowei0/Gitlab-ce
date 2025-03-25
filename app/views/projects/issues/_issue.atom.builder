# frozen_string_literal: true

xml.entry do
  xml.title issue.title
  xml.link href: project_issue_url(@project, issue, host: Gitlab.config.gitlab.url)
  xml.id project_issue_url(@project, issue, host: Gitlab.config.gitlab.url)
  xml.updated issue.updated_at.xmlschema
  xml.summary issue.description, type: 'html' if issue.description
  xml.category term: issue.milestone&.title, label: 'Milestone' if issue.milestone
  xml.category term: issue.labels.map(&:name).join(','), label: 'Labels' if issue.labels.any?
  xml.author do
    xml.name issue.assignees.map(&:name).join(', ')
  end
end
