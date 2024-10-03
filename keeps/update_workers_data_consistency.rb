# frozen_string_literal: true

module Keeps
  class UpdateWorkersDataConsistency < ::Gitlab::Housekeeper::Keep
    WORKER_DIRS = %w[app/workers/*.rb ee/app/workers/*.rb].freeze

    def initialize(...)
      @groups_helper = ::Keeps::Helpers::Groups.new
      @review_roulette_helper = ::Keeps::Helpers::ReviewerRoulette.new

      super
    end

    def each_change
      Dir.glob(WORKER_DIRS).each do |worker_path|
        ::Keeps::Helpers::FileHelper.new(worker_path).each_node(:send) do |worker_name, node, file_rewriter|
          next if node.method_name != :data_consistency

          next unless node.node_parts[2].node_parts.first == :always

          file_rewriter.replace(node.loc.expression, 'data_consistency :sticky')

          File.write(worker_path, file_rewriter.process.lstrip)

          yield(build_change(worker_path, worker_name.to_s))
        end
      end
    end

    private

    attr_reader :groups_helper, :review_roulette_helper

    def build_change(worker_path, worker_name)
      change = ::Gitlab::Housekeeper::Change.new
      change.title = "Update #{worker_name} data consistency to `sticky`".truncate(70, omission: '')
      change.identifiers = [worker_name, worker_path]
      change.labels = labels(worker_name)
      change.reviewers = pick_reviewers(worker_name, change.identifiers)
      change.changed_files = [worker_path]

      change.description = <<~MARKDOWN.chomp
        ## What does this MR do and why?

        It updates `#{worker_name}` data consistency from `:always` to `:sticky`.

        You can read more about the Sidekiq Workers `data_consistency` in
        https://docs.gitlab.com/ee/development/sidekiq/worker_attributes.html#job-data-consistency-strategies.

        Currently, the `gitlab-housekeeper` is not always capable of updating all references, so you must check the diff and pipeline failures to confirm if there are any issues.
        If the worker was already updated or if the worker it's being removed in another merge request, consider closing this merge request.
      MARKDOWN

      change
    end

    def labels(worker_name)
      group_labels = groups_helper.labels_for_feature_category(worker_feature_category(worker_name))

      group_labels + %w[maintenance::scalability type::maintenance severity::3 priority::1]
    end

    def pick_reviewers(worker_name, identifiers)
      groups_helper.pick_reviewer_for_feature_category(
        worker_feature_category(worker_name),
        identifiers,
        fallback_feature_category: 'database'
      )
    end

    def worker_feature_category(worker_name)
      workers_meta.find { |entry| entry[:worker_name].to_s == worker_name.to_s }[:feature_category].to_s
    end

    def workers_meta
      @workers_meta ||= Gitlab::SidekiqConfig::QUEUE_CONFIG_PATHS.flat_map do |yaml_file|
        YAML.load_file(yaml_file)
      end
    end
  end
end
