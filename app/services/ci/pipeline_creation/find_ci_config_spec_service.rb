# frozen_string_literal: true

module Ci
  module PipelineCreation
    class FindCiConfigSpecService
      include Gitlab::Utils::StrongMemoize

      Error = Class.new(StandardError)

      # This service is used by the frontend to display inputs as an HTML form
      # when creating a pipeline as a web request.
      # For the reason we are defaulting `pipeline_source` to be `web`.
      def initialize(current_user:, project:, ref:, pipeline_source: :web)
        @current_user = current_user
        @project = project
        @ref = ref
        @pipeline_source = pipeline_source
      end

      def execute
        return ServiceResponse.error(message: 'ref not found') unless sha
        return ServiceResponse.error(message: 'config not found') unless config.exists?

        # Since CI Config path is configurable (local, other project, URL) we translate
        # all supported config types into an `include: {...}` statement.
        # The inputs we are looking for are not directly defined at this level of YAML
        # but inside the included file.
        if config.internal_include_prepended?
          # We need to read the uninterpolated YAML of the included file.
          yaml_content = ::Gitlab::Ci::Config::Yaml.load!(config.content)
          content = content_of_internal_include(yaml_content)

          # We should not expect this to happen becaue all configs with "internal include" must
          # have 1 `include` file.
          raise Error, 'invalid include file' unless content

          spec = load_spec(content)
          success_response(spec)
        else
          # For now we do nothing. The unsupported case is `ProjectConfig::SecurityPolicyDefault`
          # which is used when the project has no CI config explicitly defined but it's enforced
          # by default using policies.
          success_response({})
        end

        ServiceResponse.success(payload: { spec: spec })
      rescue Error => e
        ::Gitlab::ErrorTracking.track_and_raise_for_dev_exception(e, config_source: config.source)
        success_response({})
      end

      private

      attr_reader :current_user, :project, :ref, :pipeline_source

      def success_response(spec)
        ServiceResponse.success(payload: { spec: spec })
      end

      def config
        ::Gitlab::Ci::ProjectConfig.new(project: project, ref: ref, sha: sha, pipeline_source: pipeline_source)
      end
      strong_memoize_attr :config

      def load_spec(content)
        Gitlab::Ci::Config::Yaml::Loader.new(content).load_uninterpolated_yaml.spec
      end

      def content_of_internal_include(content)
        files = ::Gitlab::Ci::Config::External::Mapper.new(content, context).process
        files.first&.content
      end

      def context
        ::Gitlab::Ci::Config::External::Context.new(
          project: project,
          sha: sha,
          user: current_user)
      end
      strong_memoize_attr :context

      def sha
        project.commit(ref)&.sha
      end
      strong_memoize_attr :sha
    end
  end
end
