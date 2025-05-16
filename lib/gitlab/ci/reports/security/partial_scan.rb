# frozen_string_literal: true

module Gitlab
  module Ci
    module Reports
      module Security
        class PartialScan
          attr_accessor :scan_mode

          def initialize(params = {})
            @scan_mode = params['scan_mode']
          end
        end
      end
    end
  end
end
