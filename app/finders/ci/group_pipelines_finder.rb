# frozen_string_literal: true

module Ci
  class GroupPipelinesFinder
    include UpdatedAtFilter
    include CreatedAtFilter
    include PipelineRefFilterIncludingReservedRefNames

    attr_reader :group, :pipelines, :params, :current_user

    ALLOWED_INDEXED_COLUMNS = %w[id status ref updated_at created_at user_id].freeze

    def initialize(group, current_user, params = {})
      @group = group
      @current_user = current_user
      @params = params
      @pipelines = group_pipelines
    end

    def execute
      return Ci::Pipeline.none unless group

      items = prefiltered_pipelines
      items = by_source(items)

      sort_items(items)
    end

    private

    def group_pipelines
      authorized_project_ids = get_authorized_project_ids

      if authorized_project_ids.any?
        Ci::Pipeline.for_project(authorized_project_ids)
      else
        Ci::Pipeline.none
      end
    end

    def get_authorized_project_ids
      return [] unless group

      projects = if params[:include_subgroups]
                   Project.for_group_and_its_subgroups(group)
                 else
                   group.projects
                 end

      authorized_projects = if current_user
                              projects.public_or_visible_to_user(current_user)
                            else
                              projects.public_only
                            end

      # rubocop: disable Database/AvoidUsingPluckWithoutLimit -- We have to use pluck here to avoid CrossSchemaAccessErrors.
      # rubocop: disable CodeReuse/ActiveRecord -- We can't use the pagination limit because not all projects have pipelines.
      authorized_projects.pluck(:id)
      # rubocop: enable Database/AvoidUsingPluckWithoutLimit
      # rubocop: enable CodeReuse/ActiveRecord
    end

    def prefiltered_pipelines
      return pipelines if params[:source] == 'parent_pipeline'

      pipelines.no_child
    end

    def by_source(items)
      return items unless ::Ci::Pipeline.sources.key?(params[:source])

      items.with_pipeline_source(params[:source])
    end

    # rubocop: disable CodeReuse/ActiveRecord -- We construct the order dynamically and can't use a scope for this.
    def sort_items(items)
      order_by = if ALLOWED_INDEXED_COLUMNS.include?(params[:order_by])
                   params[:order_by]
                 else
                   :id
                 end

      sort = if /\A(ASC|DESC)\z/i.match?(params[:sort])
               params[:sort]
             else
               :desc
             end

      items.order(order_by => sort)
    end
    # rubocop: enable CodeReuse/ActiveRecord
  end
end
