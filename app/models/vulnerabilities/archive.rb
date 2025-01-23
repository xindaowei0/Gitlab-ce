# frozen_string_literal: true

module Vulnerabilities
  class Archive < ApplicationRecord
    self.table_name = 'vulnerability_archives'

    belongs_to :project, required: true

    has_many :archived_records, class_name: 'Vulnerabilities::ArchivedRecord'

    validates :date, presence: true, uniqueness: true
  end
end
