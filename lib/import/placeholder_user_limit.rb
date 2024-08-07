# frozen_string_literal: true

# TODO issue https://gitlab.com/gitlab-org/gitlab/-/issues/455903 says to document
# Customers need to set up their paid namespace before the import.
# which could be part of docs issue https://gitlab.com/gitlab-org/gitlab/-/issues/473042
#
# Also add docs about how SM and Dedicated can set limits
#
# The EE module returns limits based on plan and seat count of the root namespace.
module Import
  class PlaceholderUserLimit
    UNLIMITED = 0
    LIMIT_TIER_1 = :import_placeholder_user_limit_tier_1
    CACHE_TTL = 1.minute
    LIMIT_CACHE_TTL = 1.hour

    def initialize(namespace:)
      @root_namespace = namespace.root_ancestor
    end

    def exceeded?
      return false if unlimited?

      # If the limit has been exceeded, we cache the result for 1 minute.
      # This optimizes checking the limit once it has been reached at the expense
      # of a delay in the limit being eased if placeholder users are deleted during a reassignment.
      cache.read(cache_key).present? || calculate_has_exceeded.tap do |has_exceeded|
        Gitlab::ApplicationContext.with_context(namespace: root_namespace) do
          Import::Framework::Logger.info(
            message: 'Placeholder user limit exceeded for namespace',
            limit: limit
          )
        end

        cache.write(cache_key, true, timeout: CACHE_TTL) if has_exceeded
      end
    end

    private

    attr_reader :root_namespace

    def calculate_has_exceeded
      count = ::Import::SourceUser.namespace_placeholder_user_count(root_namespace)
      return false unless count > 0

      count >= limit
    end

    def limit
      cached_limit = cache.read_integer(limit_cache_key)
      return cached_limit unless cached_limit.nil?

      calculate_limit.tap do |limit|
        # As finding the limit involves DB look ups to determine the plan and seat count (in EE)
        # and these details rarely change, we cache for 1 hour.
        cache.write(limit_cache_key, limit, timeout: LIMIT_CACHE_TTL)
      end
    end

    def calculate_limit
      plan.actual_limits.limit_for(limit_name) || UNLIMITED
    end

    def unlimited?
      limit == UNLIMITED
    end

    # This is overridden in EE to return limit names based on licensed seats
    def limit_name
      LIMIT_TIER_1
    end

    def plan
      @plan ||= root_namespace.actual_plan
    end

    def cache
      Gitlab::Cache::Import::Caching
    end

    def cache_key
      "import_placeholder_user_limit:exceeded:#{root_namespace.id}"
    end

    def limit_cache_key
      "import_placeholder_user_limit:limit:#{root_namespace.id}"
    end
  end
end

Import::PlaceholderUserLimit.prepend_mod
