# frozen_string_literal: true

module ActiveContext
  module Concerns
    module Syncable
      extend ActiveSupport::Concern

      included do
        attr_accessor :saved_changes_for_sync

        before_save :store_changes_for_sync
      end

      class_methods do
        def sync_with_active_context(on:, using:, condition: nil)
          case on
          when :create then after_create_commit(if: condition, &using)
          when :update then after_update_commit(if: condition, &using)
          when :destroy then after_destroy_commit(if: condition, &using)
          else after_commit(if: condition, &using)
          end
        end
      end

      def store_changes_for_sync
        self.saved_changes_for_sync = changes
      end

      def changed?(keys)
        return false unless saved_changes_for_sync.present?

        Array(keys).any? { |key| saved_changes_for_sync.key?(key.to_s) }
      end
    end
  end
end
