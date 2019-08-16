# frozen_string_literal: true

class Admin::BackgroundJobsController < Admin::ApplicationController
  before_action :set_cancel_job, only: [:show, :update]

  def show
  end

  def update
    jid = params[:jid]

    if jid
      Gitlab::SidekiqStatus::Monitor.mark_job_as_cancelled(params[:jid])
      Gitlab::SidekiqStatus::Monitor.cancel_job(params[:jid])
    end

    redirect_to sction: "show"
  end

  private

  def set_cancel_job
    @cancel_job = ''
  end
end
