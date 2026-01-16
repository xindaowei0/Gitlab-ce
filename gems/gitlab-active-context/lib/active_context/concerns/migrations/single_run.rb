# frozen_string_literal: true

module ActiveContext
  module Concerns
    module Migrations
      module SingleRun
        extend ActiveSupport::Concern

        def completed?
          true
        end
      end
    end
  end
end
