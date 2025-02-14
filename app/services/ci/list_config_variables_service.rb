# frozen_string_literal: true

module Ci
  class ListConfigVariablesService < ::BaseService
    def execute(ref)
      sha = project.commit(ref).try(:sha)
      config = ::Gitlab::Ci::ProjectConfig.new(project: project, sha: sha)

      return {} if !config.project_setting? || !config.exists?

      result = spec(config, sha)

      result[:inputs].transform_values do |details|
        { value: details[:default], description: details[:description] }
      end
    end

    private

    def spec(config, sha)
      context = ::Gitlab::Ci::Config::External::Context.new(project: project, user: current_user, sha: sha)
      yaml_content = ::Gitlab::Ci::Config::Yaml.load!(config.content)
      locations = yaml_content[:include]
      files = ::Gitlab::Ci::Config::External::Mapper::Matcher.new(context).process(locations)

      file = files.first

      file.validate_location!
      file.preload_context if file.valid?
      file.validate_context! if file.valid?
      file.preload_content if file.valid?
      file.validate_content! if file.valid?

      Gitlab::Ci::Config::Yaml::Loader.new(file.content).load_uninterpolated_yaml.spec
    end
  end
end
