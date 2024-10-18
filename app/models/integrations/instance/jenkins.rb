# frozen_string_literal: true

module Integrations
  module Instance
    class Jenkins < BaseCi
      include Integrations::Base::BaseJenkins

      has_one :service_hook, inverse_of: :instance_integration, foreign_key: :instance_integration_id
    end
  end
end
