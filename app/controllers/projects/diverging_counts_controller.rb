# frozen_string_literal: true

class Projects::DivergingCountsController < Projects::ApplicationController
  before_action :require_non_empty_project
  before_action :authorize_download_code!

  def index
    respond_to do |format|
      format.json do
        service = Branches::DivergingCommitCountsService.new(repository)
        refs = params[:refs] || []

        render json: refs.to_h { |ref| [ref, service.call(ref)] }
      end
    end
  end
end
