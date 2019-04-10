# frozen_string_literal: true

class InstanceClusterable
  def clusters
    Clusters::Cluster.instance_type
  end

  def ancestors_upto(top = nil, hierarchy_order: nil)
    Clusters::Cluster.none
  end
end
