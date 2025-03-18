# frozen_string_literal: true

module Groups
  module Actions
    extend ActiveSupport::Concern

    included do
      before_action :authorize_remove_group!, only: :destroy

      feature_category :groups_and_projects, [:destroy]

      urgency :low, [:destroy]

      skip_cross_project_access_check :destroy
    end

    def destroy
      Groups::DestroyService.new(group, current_user).async_execute
      message = format(_("Group '%{group_name}' is being deleted."), group_name: group.full_name)

      respond_to do |format|
        format.html do
          flash[:toast] = message
          redirect_to root_path, status: :found
        end

        format.json do
          render json: { message: message }
        end
      end
    rescue Groups::DestroyService::DestroyError => error
      respond_to do |format|
        format.html do
          redirect_to edit_group_origin_location, status: :unprocessable_entity
        end

        format.json do
          render json: { message: error.message }, status: :unprocessable_entity
        end
      end
    end

    private

    def edit_group_origin_location
      if params.permit(group: :redirect_target).dig(:group, :redirect_target) == 'repository_settings'
        group_settings_repository_path(group, anchor: 'js-default-branch-name')
      else
        edit_group_path(group, anchor: params.permit(:update_section)[:update_section])
      end
    end
  end
end

Groups::Actions.prepend_mod
