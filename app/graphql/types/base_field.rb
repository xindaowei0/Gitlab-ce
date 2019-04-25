# frozen_string_literal: true

module Types
  class BaseField < GraphQL::Schema::Field
    prepend Gitlab::Graphql::Authorize

    DEFAULT_COMPLEXITY = 1

    def initialize(*args, **kwargs, &block)
      # complexity is already defaulted to 1, but let's make it explicit
      kwargs[:complexity] ||= set_complexity(kwargs[:resolver_class])

      super(*args, **kwargs, &block)
    end

    private

    def set_complexity(resolver_class)
      if resolver_class
        resolver_complexity
      else
        DEFAULT_COMPLEXITY
      end
    end

    def resolver_complexity
      proc do |ctx, args, child_complexity|
        page_size = @max_page_size || ctx.schema.default_max_page_size
        limit_value = [args[:first], args[:last], page_size].compact.min

        # Resolvers may add extra complexity depending on used arguments
        complexity = child_complexity + self.resolver&.try(:resolver_complexity, args).to_i

        # Resolvers may add extra complexity depending on number of items being loaded.
        multiplier = self.resolver&.try(:complexity_multiplier, args).to_f
        complexity += complexity * limit_value * multiplier

        complexity.to_i
      end
    end
  end
end
