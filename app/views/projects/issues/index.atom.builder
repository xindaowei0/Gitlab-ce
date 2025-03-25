# frozen_string_literal: true

# rubocop: disable CodeReuse/ActiveRecord
xml.instruct!
xml.feed 'xmlns' => 'http://www.w3.org/2005/Atom',
  'xmlns:media' => 'http://search.yahoo.com/mrss/',
  'xmlns:gitlab' => 'http://gitlab.com/ns/1.0' do
  xml.title   "#{@project.name} issues"
  xml.link    href: url_for(safe_params.merge(host: Gitlab.config.gitlab.url)),
    rel: "self",
    type: "application/atom+xml"
  xml.link    href: project_issues_url(@project, host: Gitlab.config.gitlab.url),
    rel: "alternate",
    type: "text/html"
  xml.id      project_issues_url(@project, host: Gitlab.config.gitlab.url)
  xml.updated @issues.first.updated_at.xmlschema if @issues.reorder(nil).any?

  xml << render(partial: 'issues/issue', collection: @issues) if @issues.reorder(nil).any?
end
# rubocop: enable CodeReuse/ActiveRecord
