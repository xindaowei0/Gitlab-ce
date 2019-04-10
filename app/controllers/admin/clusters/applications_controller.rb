# frozen_string_literal: true

class Admin::Clusters::ApplicationsController < Clusters::ApplicationsController
  private

  def clusterable
    @clusterable ||= InstanceClusterablePresenter.fabricate(InstanceClusterable.new, current_user: current_user)
  end
end
