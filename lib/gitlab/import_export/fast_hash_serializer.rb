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
    class FastHashSerializer
      attr_reader :subject, :tree

      class JSONBatchRelation
        def initialize(relation, options, preloads)
          @relation = relation
          @options = options
          @preloads = preloads
        end

        def to_json(options = {})
          result = String.new
          items = 0

          batch = @relation
          batch = batch.preload(@preloads) if @preloads
          batch.each do |item|
            result.concat(",") unless result.empty?
            result.concat(item.to_json(@options))
            items += 1
          end

          result
        end

        def as_json(*)
          raise NotImplementedError
        end
      end

      def initialize(subject, tree)
        @subject = subject
        @tree = tree
      end

      # Serializes the subject into a Hash for the given option tree
      # (e.g. Project#as_json)
      def execute
        if Feature.enabled?(:import_export_fast_serialize, default_enabled: true)
          simple_serialize
            .merge(includes_serialize)
        else
          full_serialize
        end
      end

      private

      def full_serialize
        subject.as_json(tree)
      end

      def simple_serialize
        subject.as_json(
          tree.merge(include: nil, preloads: nil))
      end

      def includes_serialize
        return {} unless includes

        includes.map do |definition|
          # definition:
          # { labels: { includes: ... } }
          key = definition.first.first
          options = definition.first.second

          [key.to_s, include_serialize(key, options)]
        end.compact.to_h
      end

      def include_serialize(key, options)
        record = subject.public_send(key)
        return unless record

        # no has-many relation
        unless record.is_a?(ActiveRecord::Relation)
          raise "Invalid type of #{key} is #{record.class}" unless record.respond_to?(:as_json)

          return record.as_json(options)
        end

        data = []

        record.in_batches(of: 100) do |batch| # rubocop:disable Cop/InBatches
          data.append(JSONBatchRelation.new(batch, options, preloads[key]))
        end

        data
      end

      def includes
        tree[:include]
      end

      def preloads
        tree[:preload]
      end
    end
  end
end
