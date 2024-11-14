# frozen_string_literal: true

module RuboCop
  module Cop
    module Lint
      class MethodCount < RuboCop::Cop::Base
        def on_new_investigation
          @methods = 0
          @namespaces = []
        end

        def on_class(node)
          @name = @namespaces + identifiers_for(node)
        end

        def on_module(node)
          return if @name

          @namespaces.concat identifiers_for(node)
        end

        def on_def(_node)
          @methods += 1
        end

        def on_sdef(_node)
          @methods += 1
        end

        def on_investigation_end
          name = (@name || @namespaces).join('::')

          global_limit = cop_config.fetch('GlobalLimit', 10)
          local_limit = cop_config.fetch('Limit', {})[name]

          limit = local_limit || global_limit

          if @methods > limit
            if local_limit
              add_global_offense("#{name}: #{@methods} # Local limit exceeded")
            else
              add_global_offense("#{name}: #{@methods} # Global limit exceeded")
            end
          elsif @methods < limit
            if local_limit
              if local_limit <= global_limit
                add_global_offense("#{name}: #{@methods} # Local limit decreased. Remove #{name} from config")
              else
                add_global_offense("#{name}: #{@methods} # Local limit decreased. Adjust the config..")
              end
            end
          end
        end

        private

        def identifiers_for(node)
          node.identifier.source.sub(/^::/, '').split('::')
        end
      end
    end
  end
end
