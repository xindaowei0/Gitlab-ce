# frozen_string_literal: true

module Backup
  module Restore
    module PoolRepositories
      Result = Data.define(:disk_path, :status, :error_message)

      def self.reinitialize_pools!
        PoolRepository.includes(:source_project).find_each do |pool|
          pool.transaction do
            unless pool.source_project
              yield Result.new(disk_path: pool.disk_path, status: :skipped, error_message: nil)

              next
            end

            pool.reset!
            pool.save

            pool.schedule
          end

          yield Result.new(disk_path: pool.disk_path, status: :scheduled, error_message: nil)
        rescue StandardError => e
          yield Result.new(disk_path: pool.disk_path, status: :failed, error_message: e.message)
        end
      end
    end
  end
end
