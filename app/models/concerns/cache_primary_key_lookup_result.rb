# frozen_string_literal: true

module CachePrimaryKeyLookupResult
  extend ActiveSupport::Concern

  class_methods do
    def primary_key_lookup_enabled?
      Feature.enabled?(:cache_primary_key_lookup_result, Feature.current_request)
    end

    def cache_key_name
      @cache_key_name ||= name.underscore.pluralize
    end

    def primary_key_lookup_cache_key(id)
      "#{cache_key_name}/#{id}"
    end

    def cache_expiration_times
      @cache_expiration_times ||= begin
        ApplicationSetting.current.primary_key_cache_timeouts
      rescue NoMethodError
        {}
      end
    end

    def primary_key_lookup_cache_expiration
      cache_expiration_times[cache_key_name]&.second || 60.seconds
    end

    def find(*args)
      return super unless primary_key_lookup_enabled? && args.length == 1 && args.first.is_a?(Integer)

      id = args.first
      Rails.cache.fetch(primary_key_lookup_cache_key(id), expires_in: primary_key_lookup_cache_expiration) do
        super(id)
      end
    end
  end
end
