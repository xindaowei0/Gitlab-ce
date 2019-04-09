# frozen_string_literal: true

module PagesDomains
  class BaseService < ::BaseService
    protected

    def filtered_params
      return params if Feature.enabled?(:pages_auto_ssl)

      params
    end
  end
end
