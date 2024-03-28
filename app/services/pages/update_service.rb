# frozen_string_literal: true

module Pages
  class UpdateService < BaseService
    def execute
      Project.transaction do
        update_pages_unique_domain_enabled!
        update_pages_https_only!
      end

      project
    end

    private

    def update_pages_unique_domain_enabled!
      return unless params.key?(:pages_unique_domain_enabled)

      project.project_setting.update!(pages_unique_domain_enabled: params[:pages_unique_domain_enabled])
    end

    def update_pages_https_only!
      return unless params.key?(:pages_https_only)

      project.update!(pages_https_only: params[:pages_https_only])
    end
  end
end
