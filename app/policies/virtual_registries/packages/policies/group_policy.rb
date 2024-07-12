# frozen_string_literal: true

module VirtualRegistries
  module Packages
    module Policies
      class GroupPolicy < ::BasePolicy
        delegate(:group) { @subject.group }

        condition(:deploy_token_can_read_virtual_registry?) do
          @user.is_a?(DeployToken) && @user.read_virtual_registry && @user.has_access_to_group?(@subject.group)
        end

        rule { anonymous }.prevent_all

        rule { can?(:read_group) }.policy do
          enable :read_virtual_registry
        end

        rule { group.maintainer }.policy do
          enable :create_virtual_registry
          enable :update_virtual_registry
          enable :destroy_virtual_registry
        end

        rule { deploy_token_can_read_virtual_registry? }.policy do
          enable :read_virtual_registry
        end
      end
    end
  end
end
