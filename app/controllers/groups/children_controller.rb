# frozen_string_literal: true

module Groups
  class ChildrenController < Groups::ApplicationController
    include Gitlab::Utils::StrongMemoize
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

    def setup_children(parent)
      @children = GroupDescendantsFinder.new(
        current_user: current_user,
        parent_group: parent,
        params: descendants_params
      ).execute
    end

    private

    override :has_project_list?
    def has_project_list?
      true
    end

    def descendants_params
      params_copy = safe_params.dup
      params_copy.delete(:active) unless Feature.enabled?(:group_descendants_active_filter, current_user)
      params_copy.merge(
        active: Gitlab::Utils.to_boolean(params_copy[:active]),
        archived: Gitlab::Utils.to_boolean(params_copy[:archived], default: params_copy[:archived]),
        not_aimed_for_deletion: Gitlab::Utils.to_boolean(params_copy[:not_aimed_for_deletion])
      ).compact
    end
    strong_memoize_attr :descendants_params

    def validate_per_page
      return unless params.key?(:per_page)

      per_page = begin
        Integer(params[:per_page])
      rescue ArgumentError, TypeError
        0
      end

      respond_to do |format|
        format.json do
          render status: :bad_request, json: { message: 'per_page does not have a valid value' } if per_page < 1
        end
      end
    end

    def serialize_children(parent)
      serializer = GroupChildSerializer
        .new(current_user: current_user)
        .with_pagination(request, response)

      serializer.expand_hierarchy(parent) if expand_hierarchy?
      serializer.represent(@children, {
        upto_preloaded_ancestors_only: expand_hierarchy_preloaded_ancestors?
      })
    end

    def expand_hierarchy_preloaded_ancestors?
      descendants_params[:active] == false
    end

    def expand_hierarchy?
      descendants_params[:filter] || expand_hierarchy_preloaded_ancestors?
    end
  end
end
