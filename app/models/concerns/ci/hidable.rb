# frozen_string_literal: true

module Ci
  module Hidable
    extend ActiveSupport::Concern

    included do
      validates :hidden, inclusion: { in: [true, false] }
    end
  end
end
