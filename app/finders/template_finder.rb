# frozen_string_literal: true

class TemplateFinder
  include Gitlab::Utils::StrongMemoize

  VENDORED_TEMPLATES = HashWithIndifferentAccess.new(
    dockerfiles: ::Gitlab::Template::DockerfileTemplate,
    gitignores: ::Gitlab::Template::GitignoreTemplate,
    gitlab_ci_ymls: ::Gitlab::Template::GitlabCiYmlTemplate,
    issues: ::Gitlab::Template::IssueTemplate,
    merge_requests: ::Gitlab::Template::MergeRequestTemplate
  ).freeze

  class << self
    def build(type, project, params = {})
      if type.to_s == 'licenses'
        LicenseTemplateFinder.new(project, params) # rubocop: disable CodeReuse/Finder
      elsif type_allowed?(type)
        new(type, project, params)
      end
    end

    def all_template_names(project, type)
      return {} unless type_allowed?(type)

      build(type, project).template_names
    end

    def all_work_item_templates(group)
      return [] unless group.file_template_project_id

      build(:issues, Project.find(group.file_template_project_id)).work_item_templates
    end

    def type_allowed?(type)
      return true if type.to_s == 'licenses'

      VENDORED_TEMPLATES.key?(type)
    end
  end

  attr_reader :type, :project, :params

  attr_reader :vendored_templates
  private :vendored_templates

  def initialize(type, project, params = {})
    @type = type
    @project = project
    @params = params

    @vendored_templates = VENDORED_TEMPLATES.fetch(type)
  end

  def execute
    if params[:name]
      vendored_templates.find(params[:name], project)
    else
      vendored_templates.all(project)
    end
  end

  def template_names
    vendored_templates.template_names(project)
  end

  def work_item_templates
    templates = vendored_templates.all(project)

    ## By declaring gitaly true and disabling the request_context validation I can get the templates back as a hash
    # No connection wrapper for this Hash however, but at least I am fetching them
    templates.map! do |template|
      {
        name: template.name,
        content: template.content
      }
    end
    templates
  end
end

TemplateFinder.prepend_mod_with('TemplateFinder')
