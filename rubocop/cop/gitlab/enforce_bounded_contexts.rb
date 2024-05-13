# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      class EnforceBoundedContexts < RuboCop::Cop::Base
        DOC_LINK = "https://docs.gitlab.com/ee/development/software_design#bounded-contexts"
        MODULE_MSG = "Top-level module is not a valid bounded context: `%{identifier}`. See #{DOC_LINK}.".freeze
        CLASS_MSG = "Class is not within a valid bounded context module: `%{identifier}`. See #{DOC_LINK}.".freeze

        def on_module(node)
          all_identifiers.concat(identifiers_for(node))

          run_module_check(node)
        end

        def on_class(node)
          all_identifiers.concat(identifiers_for(node))

          run_class_check(node)
        end

        # Used by RuboCop to invalidate its cache if the contents of `config_file_path` changes.
        def external_dependency_checksum
          @external_dependency_checksum ||=
            Digest::SHA256.file(config_file_path).hexdigest
        end

        private

        def run_module_check(node)
          return if @offense_added
          return if identifiers_to_validate.empty?
          return if bounded_contexts.include?(identifiers_to_validate.first)

          @offense_added = true
          add_offense(node.loc.name, message: format(MODULE_MSG, identifier: node.identifier.source))
        end

        def run_class_check(node)
          return if @offense_added
          return if identifiers_to_validate.length > 1

          @offense_added = true
          add_offense(node.loc.name, message: format(CLASS_MSG, identifier: node.identifier.source))
        end

        def identifiers_to_validate
          # We ignore the EE namespace because it's a special case used for extending
          # the Enterprise Edition code.
          all_identifiers.shift if all_identifiers.first == "EE"
          # We ignore GraphQL top-level namespaces because it's the way organize GraphQL code.
          # These are ignored after the EE module because GraphQL code can be namespaced under EE too.
          all_identifiers.shift if %w[Mutations Resolvers Types].include?(all_identifiers.first)
          all_identifiers
        end

        def all_identifiers
          @all_identifiers ||= []
        end

        def identifiers_for(node)
          source = node.respond_to?(:identifier) ? node.identifier.source : node.source
          source.sub(/^::/, "").split("::")
        end

        def contexts_data
          YAML.load_file(config_file_path)
        end

        def config_file_path
          File.expand_path("../../../config/bounded_contexts.yml", __dir__ || ".")
        end

        def bounded_contexts
          @bounded_contexts ||= contexts_data.fetch("domains").keys + contexts_data.fetch("platform").keys
        end
      end
    end
  end
end
