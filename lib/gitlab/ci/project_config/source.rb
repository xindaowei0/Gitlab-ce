# frozen_string_literal: true

module Gitlab
  module Ci
    class ProjectConfig
      class Source
        include Gitlab::Utils::StrongMemoize

        def initialize(
          project:, sha:, custom_content: nil, pipeline_source: nil, pipeline_source_bridge: nil,
          triggered_for_branch: false, ref: nil, inputs: {})
          @project = project
          @sha = sha
          @custom_content = custom_content
          @pipeline_source = pipeline_source
          @pipeline_source_bridge = pipeline_source_bridge
          @triggered_for_branch = triggered_for_branch
          @ref = ref
          @inputs = inputs
        end

        def exists?
          strong_memoize(:exists) do
            content.present?
          end
        end

        def content
          raise NotImplementedError
        end

        # Indicates if we are prepending the content with an "internal" `include`
        def internal_include_prepended?
          false
        end

        def source
          raise NotImplementedError
        end

        def url
          nil
        end

        def inputs_for_pipeline_creation
          # For internal_include_prepended?, we already pass the inputs to the `include` statement.
          internal_include_prepended? ? {} : inputs
        end

        private

        attr_reader :project, :sha, :custom_content, :pipeline_source, :pipeline_source_bridge, :triggered_for_branch,
          :ref, :inputs

        def ci_config_path
          @ci_config_path ||= project.ci_config_path_or_default
        end

        def ci_yaml_include(config)
          yaml_content = ::Gitlab::Ci::Config::Yaml.load!(YAML.dump('include' => [config]))
          yaml_result = yaml_result_of_internal_include(yaml_content)

          YAML.dump(yaml_result.content)
        end

        def yaml_result_of_internal_include(content)
          locations = content[:include]
          return if locations.blank?

          files = ::Gitlab::Ci::Config::External::Mapper::Matcher.new(context).process(locations)

          ::Gitlab::Ci::Config::External::Mapper::Verifier.new(context).skip_load_content!.process(files)

          files.first&.load_uninterpolated_yaml
        end

        def context
          ::Gitlab::Ci::Config::External::Context.new(
            project: project,
            sha: sha)
        end
        strong_memoize_attr :context

        def include_inputs
          { inputs: inputs }
            .compact_blank
            .deep_stringify_keys # to avoid symbols in the YAML
        end
      end
    end
  end
end

Gitlab::Ci::ProjectConfig::Source.prepend_mod
