# frozen_string_literal: true

module Pages
  class UpdateService < BaseService
    include Gitlab::Allowable

    def execute
      unless can_update_page_settings?
        return ServiceResponse.error(message: _('The current user is not authorized to update the page settings'),
          reason: :forbidden)
      end

      Project.transaction do
        update_pages_unique_domain_enabled!
        update_pages_https_only!
        update_pages_default_domain_redirect!
      end

      ServiceResponse.success(payload: { project: project })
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

    def update_pages_default_domain_redirect!
      return unless params.key?(:pages_default_domain_redirect)

      not_found!('PagesDomain') unless project.pages_domain_present?(params[:pages_default_domain_redirect])

      project.project_setting.update!(pages_default_domain_redirect: params[:pages_default_domain_redirect])
    end

    def can_update_page_settings?
      current_user&.can_read_all_resources? && can?(current_user, :update_pages, project)
    end
  end
end
