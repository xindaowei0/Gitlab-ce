# frozen_string_literal: true

module Organizations
  class ProjectsController < ApplicationController
    before_action :project, only: [:edit]

    feature_category :cell

    def edit
      authorize_project_view_edit_page!(@project)
    end

    protected

    def project
      @project = Project.find_by_full_path(
        [params[:namespace_id], '/', params[:id]].join('')
      )
      @project || not_found
    end
  end
end
