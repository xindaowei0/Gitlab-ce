# frozen_string_literal: true

module Ci
  class RunnerTag < Ci::ApplicationRecord
    self.table_name = :ci_runner_tags

    query_constraints :runner_id, :runner_type

    before_validation :set_runner_type, on: :create, if: -> { runner && runner_type.nil? }

    enum :runner_type, Ci::Runner.runner_types

    belongs_to :runner, ->(runner_tag) { in_partition(runner_tag, partition_foreign_key: :runner_type) }, # rubocop:disable Rails/InverseOf -- Will be added once association on runner is added
      class_name: 'Ci::Runner', partition_foreign_key: :runner_type, optional: false
    belongs_to :tag, class_name: 'Ci::Tag', optional: false

    validates :runner_type, presence: true
    validates :sharding_key_id, presence: true

    private

    def set_runner_type
      self.runner_type = runner.runner_type
    end
  end
end
