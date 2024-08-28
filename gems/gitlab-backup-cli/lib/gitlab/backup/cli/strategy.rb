# frozen_string_literal: true

module Gitlab
  module Backup
    module Cli
      # TODO Change module name to better reflect the purpose

      # A backup will by default use STREAM strategy where content is streamed to the archive
      # With COPY strategy, files are copied first to a temporary location before they are added to the archive
      module Strategy
        STREAM = :stream
        COPY = :copy
      end
    end
  end
end
