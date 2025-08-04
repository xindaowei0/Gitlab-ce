# frozen_string_literal: true

module Groups # rubocop:disable Gitlab/BoundedContexts -- the Groups module already exists and holds other services as well
  module GroupLinks
    class BaseService < ::Groups::BaseService
    end
  end
end
