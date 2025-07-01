# frozen_string_literal: true

module StubLoadBalancerFeatureFlags
  def stub_load_balancer_feature_flags(flag_mappings)
    flag_mappings.each do |flag, value|
      allow(Gitlab::Database::LoadBalancing::Callbacks).to receive(:feature_enabled?).with(flag, anything).and_return(value)
    end
  end
end
