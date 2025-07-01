# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
end

module Ci
  class ApplicationRecord < ApplicationRecord
    self.abstract_class = true
  end
end

module Sec
  class ApplicationRecord < ApplicationRecord
    self.abstract_class = true
  end
end
