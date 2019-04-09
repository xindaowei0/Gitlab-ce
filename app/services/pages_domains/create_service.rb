# frozen_string_literal: true

module PagesDomains
  class CreateService < ::PagesDomains::BaseService
    def execute
      project.pages_domains.create(filtered_params)
    end
  end
end
