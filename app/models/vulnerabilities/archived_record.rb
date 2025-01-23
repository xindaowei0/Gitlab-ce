module Vulnerabilities
  class ArchivedRecord < ApplicationRecord
    include BulkInsertSafe

    self.table_name = 'vulnerability_archived_records'

    belongs_to :project, required: true
    belongs_to :archive, class_name: 'Vulnerabilities::Archive', required: true

    validates :vulnerability_id, presence: true
  end
end
