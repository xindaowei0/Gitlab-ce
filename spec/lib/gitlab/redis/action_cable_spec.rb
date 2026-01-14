# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Redis::ActionCable, feature_category: :redis do
  context 'as a redis wrapper' do
    let(:instance_specific_config_file) { "config/redis.action_cable.yml" }

    include_examples "redis_new_instance_shared_examples", 'action_cable', Gitlab::Redis::SharedState
  end
end
