# frozen_string_literal: true

module WorkItems
  module Widgets
    class Resources < Base
      delegate :zoom_meetings, to: :work_item
    end
  end
end
