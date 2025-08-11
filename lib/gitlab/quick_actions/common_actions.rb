# frozen_string_literal: true

module Gitlab
  module QuickActions
    module CommonActions
      extend ActiveSupport::Concern
      include Gitlab::QuickActions::Dsl
    end
  end
end
