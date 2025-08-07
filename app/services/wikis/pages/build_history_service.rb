# frozen_string_literal: true

module Wikis
  module Pages
    class BuildHistoryService < BaseContainerService
      HistoryEntry = Data.define(:commit, :filename)

      def execute
        entries = commits.zip(filenames).map { |commit, filename| HistoryEntry.new(commit, filename) }

        ServiceResponse.success(payload: { history_entries: entries })
      end

      private

      def wiki_page
        params[:page]
      end

      def commits
        params[:commits]
      end

      def filenames
        filenames = commits.each_with_object([wiki_page.page.path]) do |commit, filenames|
          diff_file = commit.diffs.diff_file_with_new_path(filenames.last)
          diff_file ||= commit.diffs.diff_file_with_old_path(filenames.last)

          filename = diff_file.new_path if diff_file.new_file?
          filename ||= diff_file.old_path

          filenames.append(filename)
        end

        filenames.map { |filename| Wiki.strip_extension(filename) }
      end
    end
  end
end
