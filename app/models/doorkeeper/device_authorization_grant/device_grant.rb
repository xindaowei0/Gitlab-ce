# frozen_string_literal: true

module Doorkeeper # rubocop:disable Gitlab/NamespacedClass,Gitlab/BoundedContexts -- Override from a gem
  module DeviceAuthorizationGrant
    class DeviceGrant < ApplicationRecord
      include Doorkeep::DeviceAuthorizationGrant::DeviceGrantMixin

      belongs_to :organization, class_name: 'Organizations::Organization'
    end
  end
end
