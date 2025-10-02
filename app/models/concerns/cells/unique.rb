# frozen_string_literal: true

module Cells
  module Unique
    extend ActiveSupport::Concern

    BUCKET_TYPE = Gitlab::Cells::TopologyService::ClaimBucket::BucketType
    OWNER_TYPE = Gitlab::Cells::TopologyService::ClaimOwner::OwnerType
    SOURCE_TABLE = Gitlab::Cells::TopologyService::ClaimSource::SourceTable

    included do
      after_save :inspect_save_changes
      before_destroy :inspect_destroy_changes
      cells_config
    end

    class_methods do
      attr_reader :cells_type, :cells_source_table

      def cells_unique_attributes
        @cells_unique_attributes ||= {}
      end

      def cells_unique_has_many_associations
        @cells_unique_has_many_associations ||= []
      end

      def cells_config(
        type: OWNER_TYPE::UNSPECIFIED,
        source_table: SOURCE_TABLE::UNSPECIFIED)
        @cells_type = type
        @cells_source_table = source_table
      end

      def cells_unique_attribute(name, type:)
        cells_unique_attributes[name] = { type: type }
      end

      def cells_unique_has_many(name)
        cells_unique_has_many_associations << name
      end
    end

    def self.claim_and_commit(changes)
      if changes.empty?
        yield if block_given?
      else
        pp changes

        claim_client = Gitlab::TopologyServiceClient::ClaimService.new
        claim_client.claim_and_commit(changes) do
          yield if block_given?
        end
      end
    end

    def self.rollback
      claim_client = Gitlab::TopologyServiceClient::ClaimService.new
      claim_client.rollback do
        yield
      end
    end

    private

    def inspect_save_changes
      return unless Gitlab.config.cell.enabled
      return unless Feature.enabled?(:cells_unique_claims)

      InspectChanges.new(self).inspect_changes
    end

    def inspect_destroy_changes
      return unless Gitlab.config.cell.enabled
      return unless Feature.enabled?(:cells_unique_claims)

      InspectChanges.new(self, destroy: true).inspect_changes
    end
  end
end
