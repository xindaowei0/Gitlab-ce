# frozen_string_literal: true

module Todos
  module Destroy
    class DeleteTodosForMissingTargetsService
      BATCH_SIZE = 100

      def initialize(todos)
        @candidates = todos.select { |todo| todo.target.nil? }
      end

      def execute
        return if candidates.empty?

        affected_users = candidates
                           .group_by(&:target_type)
                           .flat_map { |type, items| execute_for_type(type, items) }
                           .uniq

        invalidate_todos_cache_counts(affected_users)
      end

      private

      attr_reader :candidates

      def execute_for_type(type, items)
        target_ids = items.map(&:target_id).uniq

        klass = type.constantize
        # rubocop: disable CodeReuse/ActiveRecord -- We do not really want to re-use this logic elsewhere
        inner_query = Todo.select(:id).for_target(target_ids).for_type(type)
                          .where.not(target_id: klass.select(:id).where(id: target_ids))
                          .limit(BATCH_SIZE)
        # rubocop: enable CodeReuse/ActiveRecord

        delete_query = <<~SQL
          DELETE FROM "#{Todo.table_name}"
          WHERE id IN (#{inner_query.to_sql})
          RETURNING user_id, target_id, created_at
        SQL

        removed_targets = []
        user_ids = []

        loop do
          result = Todo.connection.execute(delete_query)

          break if result.cmd_tuples == 0

          result.each do |item|
            removed_targets << item['target_id']
            user_ids << item['user_id']

            if item['created_at'] > 60.days.ago
              # Apparently there must be a code path of todos being around for deleted entities.
              # We should deal with that and log it somewhere
            end
          end
        end

        not_removed = target_ids - removed_targets
        if not_removed.any?
          # Somehow we got target: nil, even though the target still exists?
          # We should log it somewhere
        end

        user_ids
      rescue NameError
        # Somehow type.constantize failed
        # We should log it somewhere
        []
      end

      def invalidate_todos_cache_counts(user_ids)
        user_ids.each do |id|
          # Only build a user instance since we only need its ID for
          # `User#invalidate_todos_cache_counts` to work.
          User.new(id: id).invalidate_todos_cache_counts
        end
      end
    end
  end
end
