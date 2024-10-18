# frozen_string_literal: true

module Integrations
  module Instance
    class Integration < ApplicationRecord
      include Integrations::Base::BaseIntegration

      self.table_name = 'instance_integrations'
    end
  end
end

