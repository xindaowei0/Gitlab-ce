# frozen_string_literal: true

class Projects::WorkloadsController < Projects::ApplicationController
  include ::Gitlab::Utils::StrongMemoize
  before_action :workload

  def show
    @build = workload.pipeline.builds.first

    # TODO: redirect_to is not fully abstracting users from the underlying build but rendering directly does not work so
    # redirect_to may be a stop-gap for now.
    #render 'projects/jobs/show'

    redirect_to project_job_path(workload.project, @build)
  end

  def build
    strong_memoize(:build) do
      ::Ci::Workloads::Workload.find(params[:id]).tap do |workload|
        build = workload.pipeline&.builds&.first
        render_404 unless build
        render_404 unless can?(current_user, :read_build, build)
      end
    end
  end

  def workload
    strong_memoize(:workload) do
      ::Ci::Workloads::Workload.find(params[:id]).tap do |workload|
        # TODO: Should we have a read_workload policy? Here we know we're only rendering the pipeline so this is
        # sufficient but could lead to issues in future.
        workload
      end
    end
  end
end
