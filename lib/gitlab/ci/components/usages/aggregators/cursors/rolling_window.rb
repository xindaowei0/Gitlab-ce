# frozen_string_literal: true

module Gitlab
  module Ci
    module Components
      module Usages
        module Aggregators
          module Cursors
            class RollingWindow < Base
              WINDOW_LENGTH = 30.days

              private

              def use_default_window_when_lagging?
                true
              end

              def default_window
                Window.new(today - WINDOW_LENGTH, today - 1.day)
              end

              def next_window
                Window.new(window.start_date + 1.day, window.end_date + 1.day)
              end
            end
          end
        end
      end
    end
  end
end
