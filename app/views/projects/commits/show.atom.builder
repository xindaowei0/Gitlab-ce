# frozen_string_literal: true

xml.title   "#{@project.name}:#{@ref} commits"
xml.link    href: project_commits_url(@project, @ref, format: :atom, host: Gitlab.config.gitlab.url),
  rel: "self",
  type: "application/atom+xml"
xml.link    href: project_commits_url(@project, @ref, host: Gitlab.config.gitlab.url),
  rel: "alternate",
  type: "text/html"
xml.id      project_commits_url(@project, @ref, host: Gitlab.config.gitlab.url)
xml.updated @commits.first.committed_date.xmlschema if @commits.any?

xml << render(@commits) if @commits.any?
