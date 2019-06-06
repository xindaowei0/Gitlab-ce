# frozen_string_literal: true

module PagesDomains
  class UpdateService < ::BaseService
    def execute(domain)
      domain.assign_attributes(params)

      if domain.certificate_changed?
        domain.certificate_source = 'manual'
      end

      domain.save
    end
  end
end
