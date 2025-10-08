# frozen_string_literal: true

module Cells
  module Unique
    extend ActiveSupport::Concern

    BUCKET_TYPE = Gitlab::Cells::TopologyService::Claims::V1::Bucket::Type
    SOURCE_TYPE = Gitlab::Cells::TopologyService::Claims::V1::Source::Type
    SUBJECT_TYPE = Gitlab::Cells::TopologyService::Claims::V1::Subject::Type

    included do
      after_save :inspect_save_changes
      before_destroy :inspect_destroy_changes
      cells_config
    end

    class_methods do
      attr_reader :cells_type, :cells_source_type

      def cells_unique_attributes
        @cells_unique_attributes ||= {}
      end

      def cells_unique_has_many_associations
        @cells_unique_has_many_associations ||= []
      end

      def cells_config(
        type: default_type,
        source_type: default_source_type)
        @cells_type = type
        @cells_source_type = source_type
      end

      def default_source_type
        source_type_name = "RAILS_TABLE_#{table_name.upcase}"

        if SOURCE_TYPE.const_defined?(source_type_name)
          SOURCE_TYPE.const_get(source_type_name, false)
        else
          SOURCE_TYPE::UNSPECIFIED
        end
      end

      def default_type
        subject_type_name = name.demodulize.upcase

        if SUBJECT_TYPE.const_defined?(subject_type_name)
          SUBJECT_TYPE.const_get(subject_type_name, false)
        else
          SUBJECT_TYPE::UNSPECIFIED
        end
      end

      def cells_unique_attribute(name, type:)
        cells_unique_attributes[name] = { type: type }
      end

      def cells_unique_has_many(name)
        cells_unique_has_many_associations << name
      end
    end

    def self.claim_and_commit(changes, timeout: nil)
      if changes.empty?
        yield if block_given?
      else
        pp changes

        deadline = Time.now.to_f + timeout if timeout
        claim_client = Gitlab::TopologyServiceClient::ClaimService.new
        claim_client.claim_and_commit(changes, deadline: deadline) do
          yield if block_given?
        end
      end
    end

    def self.rollback(timeout: nil)
      deadline = Time.now.to_f + timeout if timeout
      claim_client = Gitlab::TopologyServiceClient::ClaimService.new
      claim_client.rollback(deadline: deadline) do
        yield
      end
    end

    private

    def inspect_save_changes
      return unless Gitlab.config.cell.enabled
      return unless Current.feature_cells_unique_claims

      InspectChanges.new(self).inspect_changes
    end

    def inspect_destroy_changes
      return unless Gitlab.config.cell.enabled
      return unless Current.feature_cells_unique_claims

      InspectChanges.new(self, destroy: true).inspect_changes
    end
  end
end
