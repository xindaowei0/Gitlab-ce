# frozen_string_literal: true

module Members
  class InviteUsersFinder < UsersFinder
    attr_reader :resource

    def initialize(current_user, resource, params = {})
      @current_user = current_user
      @resource = resource
      @params = params
    end
  end
end

Members::InviteUsersFinder.prepend_mod
