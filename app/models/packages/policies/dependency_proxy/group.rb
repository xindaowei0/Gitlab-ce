# frozen_string_literal: true

module Packages
  module Policies
    module DependencyProxy
      class Group
        attr_accessor :group

        delegate_missing_to :group

        def initialize(group)
          @group = group
        end
      end
    end
  end
end
