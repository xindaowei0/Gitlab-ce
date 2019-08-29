# frozen_string_literal: true

module Gitlab
  module ImportExport
    class AttributesFinder
      def initialize(config:)
        @tree = config[:tree] || {}
        @included_attributes = config[:included_attributes] || {}
        @excluded_attributes = config[:excluded_attributes] || {}
        @methods = config[:methods] || {}
        @preloads = config[:preloads] || {}
      end

      def find_root(model)
        find(model, @tree[model])
      end

      def find_excluded_keys(klass_name)
        @excluded_attributes[klass_name.to_sym]&.map(&:to_s) || []
      end

      private

      def find(model, model_tree)
        {
          only: @included_attributes[model],
          except: @excluded_attributes[model],
          methods: @methods[model],
          include: resolve_model_tree(model_tree),
          preload: resolve_preloads(model, model_tree)
        }.compact
      end

      def resolve_preloads(model, model_tree)
        model_tree_preloads =
          if model_tree
            model_tree
              .to_a
              .map { |submodel_tree| resolve_preload(model, submodel_tree) }
              .compact
          end

        model_tree_preloads.to_h
          .deep_merge(@preloads[model].to_h)
          .presence
      end

      def resolve_preload(parent_model, model)
        if model.is_a?(Hash)
          # model is:
          # {labels: [:project, {...}]}
          model_tree = model.first.second
          model = model.first.first
        end

        return if @methods[parent_model]&.include?(model)

        [model, resolve_preloads(model, model_tree)]
      end

      def resolve_model_tree(model_tree)
        return unless model_tree

        model_tree
          .map(&method(:resolve_model))
      end

      def resolve_model(model)
        model_tree = nil

        if model.is_a?(Hash)
          model_tree = model.first.second
          model = model.first.first
        end

        { model => find(model, model_tree) }
      end
    end
  end
end
