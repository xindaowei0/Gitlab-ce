# frozen_string_literal: true

module Clusters
  class ClusterPolicy < BasePolicy
    alias cluster subject

    delegate { cluster.group }
    delegate { cluster.project }
  end
end
