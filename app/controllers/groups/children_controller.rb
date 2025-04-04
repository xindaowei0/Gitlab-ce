# frozen_string_literal: true

module Groups
  class ChildrenController < Groups::ApplicationController
    extend ::Gitlab::Utils::Override

    before_action :group
    before_action :validate_per_page

    skip_cross_project_access_check :index

    feature_category :groups_and_projects

    # TODO: Set to higher urgency after resolving https://gitlab.com/gitlab-org/gitlab/-/issues/331494
    urgency :low, [:index]

    def index
      params[:sort] ||= @group_projects_sort
      parent = if params[:parent_id].present?
                 GroupFinder.new(current_user).execute(id: params[:parent_id])
               else
                 @group
               end

      if parent.nil?
        render_404
        return
      end

      setup_children(parent)

      respond_to do |format|
        format.json do
          render json: serialize_children(parent)
        end
      end
    end

    protected

    def serialize_children(parent)
      serializer = GroupChildSerializer
        .new(current_user: current_user)
        .with_pagination(request, response)

      if expand_hierarchy_to_loaded_ancestors?
        serializer.expand_hierarchy
      elsif expand_hierarchy_to_parent?
        serializer.expand_hierarchy(parent)
      end

      serializer.represent(@children, { skip_non_preloaded_ancestors: expand_hierarchy_to_loaded_ancestors? })
    end

    def setup_children(parent)
      @children = GroupDescendantsFinder.new(
        current_user: current_user,
        parent_group: parent,
        params: sanitized_params
      ).execute
    end

    private

    def expand_hierarchy_to_parent?
      sanitized_params[:filter] && sanitized_params[:active] != false
    end

    def expand_hierarchy_to_loaded_ancestors?
      sanitized_params[:active] == false
    end

    override :has_project_list?
    def has_project_list?
      true
    end

    def sanitized_params
      @sanitized_params ||= safe_params.merge(
        archived: Gitlab::Utils.to_boolean(params[:archived]) || params[:archived],
        active: Gitlab::Utils.to_boolean(params[:active])
      )
    end

    def validate_per_page
      per_page = params.to_unsafe_h.compact[:per_page]

      return if per_page.nil?

      per_page = begin
        Integer(unsafe_params[:per_page])
      rescue ArgumentError, TypeError
        0
      end

      respond_to do |format|
        format.json do
          render status: :bad_request, json: { message: 'per_page does not have a valid value' } if per_page < 1
        end
      end
    end
  end
end
