# frozen_string_literal: true

module Gitlab
  module OrphanJobArtifactFiles
    class Cleanup
      include Gitlab::Utils::StrongMemoize

      ABSOLUTE_ARTIFACT_DIR = ::JobArtifactUploader.root.freeze
      LOST_AND_FOUND = File.join(ABSOLUTE_ARTIFACT_DIR, '-', 'lost+found').freeze
      BATCH_SIZE = 500
      DEFAULT_NICENESS = 'Best-effort'

      attr_accessor :batch, :total_found, :total_cleaned
      attr_reader :limit, :dry_run, :niceness, :logger

      def initialize(limit: nil, dry_run: true, niceness: DEFAULT_NICENESS, logger: Rails.logger)
        @limit = limit
        @dry_run = dry_run
        @niceness = niceness
        @logger = logger
        @total_found = @total_cleaned = 0

        new_batch!
      end

      def run!
        log_info('Looking for orphan job artifacts to clean up')

        find_artifacts do |artifact_file|
          batch << artifact_file

          clean_batch! if batch.full?
          break if limit_reached?
        end

        clean_batch!

        log_info("Processed #{total_found} job artifacts to find and clean #{total_cleaned} orphans.")
      end

      private

      def new_batch!
        self.batch = ::Gitlab::OrphanJobArtifactFiles::CleanupBatch.new(batch_size: batch_size, logger: logger, dry_run: dry_run)
      end

      def clean_batch!
        batch.clean!

        update_stats!(batch)

        new_batch!
      end

      def update_stats!(batch)
        self.total_found += batch.artifact_files.count
        self.total_cleaned += batch.lost_and_found.count
      end

      def limit_reached?
        return false unless limit

        total_cleaned >= limit
      end

      def batch_size
        return BATCH_SIZE unless limit
        return if limit_reached?

        todo = limit - total_cleaned
        [BATCH_SIZE, todo].min
      end

      def find_artifacts
        Open3.popen3(*find_command) do |stdin, stdout, stderr, status_thread|
          stdout.each_line do |line|
            yield line
          end
        end
      end

      def find_command
        strong_memoize(:find_command) do
          cmd = %W[find -L #{ABSOLUTE_ARTIFACT_DIR}]

          # Artifacts are stored at a depth of 5, see for example:
          # shared/artifacts/2c/62/2c624232cdd221771294dfbb310aca000a0df6ac8b66b696d90ef06fdefb64a3/2019_02_27/836/628/job.log
          #                  1  2  3                                                                4          5   6
          #                  ^--^--^- three components of hashed storage project path               ^- date    |   ^- Job Artifact ID
          #                                                                                                    Job ID
          cmd += %w[-mindepth 6 -maxdepth 6]

          # Artifact directories are named on their ID
          cmd += %w[-type d]

          cmd.unshift(*%W[#{ionice} -c #{niceness}]) if ionice

          log_info("find command: '#{cmd.join(' ')}'")

          cmd
        end
      end

      def ionice
        strong_memoize(:ionice) do
          Gitlab::Utils.which('ionice')
        end
      end

      def log_info(msg, params = {})
        logger.info("#{'[DRY RUN]' if dry_run} #{msg}")
      end
    end
  end
end
