# frozen_string_literal: true

# ActiveModel::Serialization (https://github.com/rails/rails/blob/v5.0.7/activemodel/lib/active_model/serialization.rb#L184)
# is simple in that it recursively calls `as_json` on each object to
# serialize everything. However, for a model like a Project, this can
# generate a query for every single association, which can add up to tens
# of thousands of queries and lead to memory bloat.
#
# To improve this, we can do several things:

# 1. Use the option tree in http://api.rubyonrails.org/classes/ActiveModel/Serializers/JSON.html
#    to generate the necessary preload clauses.
#
# 2. We observe that a single project has many issues, merge requests,
#    etc. Instead of serializing everything at once, which could lead to
#    database timeouts and high memory usage, we take each top-level
#    association and serialize the data in batches.
#
#  For example, we serialize the first 1,000 issues and preload all of
#  their associated events, notes, etc. before moving onto the next
#  batch. When we're done, we serialize merge requests in the same way.
#  We repeat this pattern for the remaining associations specified in
#  import_export.yml.
module Gitlab
  module ImportExport
    class ProjectHashSerializer
      attr_reader :project, :tree

      def initialize(project, tree)
        @project = project
        @tree = tree
      end

      # Serializes the project into a Hash for the given option tree
      # (e.g. Project#as_json)
      def execute
        if Feature.enabled?(:import_export_fast_serialize, default_enabled: true)
          fast_serialize
        else
          project.as_json(tree)
        end
      end

      private

      def fast_serialize
        included_tree = tree.delete(:include)
        preload_tree = tree.delete(:preload)

        data = project.as_json(tree)

        # Now serialize each top-level association (e.g. issues, merge requests, etc.)
        # in batches.
        included_tree.each do |included_key|
          key = included_key.first.first
          options = included_key.first.second

          record = project.public_send(key)
          next unless record

          unless record.respond_to?(:as_json)
            raise "Invalid type of #{key} is #{record.class}"
          end

          unless record.is_a?(ActiveRecord::Relation)
            data[key.to_s] = record.as_json(options)
            next
          end

          data[key.to_s] = []

          record.in_batches do |batch| # rubocop:disable Cop/InBatches
            batch = batch.preload(preload_tree[key]) if preload_tree[key]
            data[key.to_s] += batch.as_json(options)
          end
        end

        data
      end
    end
  end
end
