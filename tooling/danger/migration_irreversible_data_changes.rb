# frozen_string_literal: true

require_relative 'suggestion'
require 'pry'

module Tooling
  module Danger
    module MigrationIrreversibleDataChanges
      include ::Tooling::Danger::Suggestor

      MATCH = %r{\A\+\s+\S+.*\.((delete|destroy)(_all)?)\b}
      DOCUMENTATION_LINK = 'https://docs.gitlab.com/development/database_review/#preparation-when-adding-data-migrations'
      MIGRATION_FILES_REGEX = %r{^db/(post_)?migrate}
      DATA_DELETION_LABEL = 'data-deletion'

      COMMENT = <<~MESSAGE_MARKDOWN.freeze
        Data migrations can carry significant risks of corruption or loss of production data. Make sure all the
        necessary actions to reduce the possibility of errors have been taken.

        ----

        For more information, see [Preparation when adding data migrations](#{DOCUMENTATION_LINK}).
      MESSAGE_MARKDOWN

      def add_comment_for_irreversible_data_changes
        return if helper.mr_labels.include?(DATA_DELETION_LABEL)

        helper.all_changed_files.grep(MIGRATION_FILES_REGEX).each do |filename|
          add_suggestion(filename: filename, regex: MATCH, comment_text: COMMENT)
        end
      end
    end
  end
end
