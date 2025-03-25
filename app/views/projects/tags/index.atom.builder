# frozen_string_literal: true

first_tag_commit = @repository.commit(@tags.first.dereferenced_target) if @tags.any?

xml.title   "#{@project.name} tags"
xml.link    href: project_tags_url(@project, @ref, format: :atom, host: Gitlab.config.gitlab.url),
  rel: 'self',
  type: 'application/atom+xml'
xml.link    href: project_tags_url(@project, @ref, host: Gitlab.config.gitlab.url),
  rel: 'alternate',
  type: 'text/html'
xml.id      project_tags_url(@project, @ref, host: Gitlab.config.gitlab.url)
xml.updated first_tag_commit.committed_date.xmlschema if first_tag_commit

xml << render(partial: 'projects/tags/tag', collection: @tags) if @tags.any?
