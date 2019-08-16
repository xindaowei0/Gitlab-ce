# frozen_string_literal: true

class Admin::BackgroundJobsController < Admin::ApplicationController
  before_action :set_cancel_job, only: [:show, :update]

  def show
  end

  def update
    Gitlab::SidekiqStatus::Monitor.cancel_job(params[:jid])

    redirect_to sction: "show"
  end

  private

  def set_cancel_job
    @cancel_job = ''
  end
end
