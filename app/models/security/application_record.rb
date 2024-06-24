# frozen_string_literal: true

module Security
  class ApplicationRecord < ::ApplicationRecord
    self.abstract_class = true

    connects_to database: { writing: :sec, reading: :sec } if Gitlab::Database.has_config?(:sec)

    def self.model_name
      @model_name ||= ActiveModel::Name.new(self, nil, name.demodulize)
    end
  end
end
