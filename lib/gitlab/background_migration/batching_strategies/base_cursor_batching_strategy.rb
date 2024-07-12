# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    module BatchingStrategies
      # Base class for batching strategy jobs that depend on cursor-based batching
      class BaseCursorBatchingStrategy
        attr_reader :connection

        def initialize(connection:)
          @connection = connection
        end

        # Must return an array of [min_cursor, max_cursor]
        def next_cursor_batch_range(table_name, prev_batch_end_cursor:, batch_size:, job_arguments:, job_class:)
          raise NotImplementedError,
            "#{self.class} does not implement #{__method__}"
        end

        # Must return a single string that can be used as the ordering key inside a cursor. This will be injected
        # into the cursor at the key `ordering_key` and will be used to sort jobs inside the database.
        # A reasonable approach if your cursor has 3 ids in it is `<first_id>/<second_id>/<third_id>` if sorts should be
        # lexicographic on the three ids.
        def ordering_key_for_cursor(cursor); end

        def encode_int_for_ordering_key(int)
          max_size = (2**64).to_s.length
          int_as_hex = int.to_s
          int_as_hex.rjust(max_size, '0')
        end

        def apply_ordering_key(cursor)
          cursor.merge('ordering_key' => ordering_key_for_cursor(cursor))
        end
      end
    end
  end
end
