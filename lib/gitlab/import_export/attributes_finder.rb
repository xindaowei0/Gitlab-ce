# frozen_string_literal: true

module Gitlab
  module ImportExport
    class AttributesFinder
      def initialize(tree:, included_attributes:, excluded_attributes:, methods:, preloads:)
        @tree = tree || {}
        @included_attributes = included_attributes || {}
        @excluded_attributes = excluded_attributes || {}
        @methods = methods || {}
        @preloads = preloads || {}
        @models = {}
      end

      def find(model)
        @models[model] ||=
          {
            only: @included_attributes[model],
            except: @excluded_attributes[model],
            methods: @methods[model],
            include: resolve_tree(model),
            preload: preloads(model)
          }.compact
      end

      def find_excluded_keys(klass_name)
        @excluded_attributes[klass_name.to_sym]&.map(&:to_s) || []
      end

      private

      def preloads(model)
        preloads = @tree[model].to_a - @methods[model].to_a - @excluded_attributes[model].to_a
        preloads = preloads.to_a.map do |preload|
          [preload, preloads(preload)]
        end

        preloads
          .to_h
          .deep_merge(@preloads[model].to_h)
          .presence
      end

      def resolve_tree(key)
        @tree[key].to_a.map do |model|
          { model => find(model) }
        end.presence
      end
    end
  end
end
