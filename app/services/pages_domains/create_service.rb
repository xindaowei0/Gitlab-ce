# frozen_string_literal: true

module PagesDomains
  class CreateService < ::BaseService
    def execute
      project.pages_domains.create(params)
    end
  end
end
