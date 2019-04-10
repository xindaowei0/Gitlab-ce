# frozen_string_literal: true

class Admin::ClustersController < Clusters::ClustersController
  layout 'admin'

  private

  def clusterable
    @clusterable ||= InstanceClusterablePresenter.fabricate(InstanceClusterable.new, current_user: current_user)
  end
end
