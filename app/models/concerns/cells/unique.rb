# frozen_string_literal: true

module Cells
  module Unique
    extend ActiveSupport::Concern

    BUCKET_TYPE = Gitlab::Cells::TopologyService::Claims::V1::Bucket::Type
    SUBJECT_TYPE = Gitlab::Cells::TopologyService::Claims::V1::Subject::Type
    SOURCE_TYPE = Gitlab::Cells::TopologyService::Claims::V1::Source::Type

    included do
      after_save :claim_save_changes
      before_destroy :claim_destroy_changes
    end

    class_methods do
      attr_reader :cells_subject_type, :cells_subject_key, :cells_source_type

      def cells_unique_attributes
        @cells_unique_attributes ||= {}
      end

      def cells_unique_has_many_associations
        @cells_unique_has_many_associations ||= []
      end

      def cells_config(subject_type:, subject_key: nil, source_type: nil)
        @cells_subject_type = subject_type
        @cells_subject_key = subject_key || :organization_id
        @cells_source_type = source_type || const_get("Gitlab::Cells::TopologyService::Claims::V1::Source::Type::RAILS_TABLE_#{table_name.upcase}")
      end

      def cells_unique_attribute(name, type:)
        cells_unique_attributes[name] = { type: type }
      end

      def cells_unique_has_many(name)
        cells_unique_has_many_associations << name
      end
    end

    private

    def claim_save_changes
      lease = ::Cells::OutstandingLease.instance
      return unless lease

      pp("claim_save_changes #{self.object_id}: #{self.class.name} #{self.id}")

      default_metadata = claim_metadata

      self.class.cells_unique_attributes.each do |attribute, config|
        next unless saved_change_to_attribute?(attribute)

        was, is = saved_change_to_attribute(attribute)

        if !was.nil? && was != is
          lease.destroy_record(default_metadata.merge({
            bucket: {
              type: config[:type],
              value: attribute_in_database(attribute)
            }
          }))
        end

        if !is.nil?
          lease.create_record(default_metadata.merge(
            bucket: {
              type: config[:type],
              value: self.public_send(attribute)
            }
          ))
        end
      end
    end

    def claim_destroy_changes
      lease = ::Cells::OutstandingLease.instance
      return unless lease

      pp("claim_destroy_changes #{self.object_id}: #{self.class.name} #{self.id}")

      default_metadata = claim_metadata

      self.class.cells_unique_attributes.each do |attribute, config|
        lease.destroy_record(default_metadata.merge(
          bucket: {
            type: config[:type],
            value: self.public_send(attribute)
          }
        ))
      end
    end

    def claim_metadata
      {
        subject: {
          type: self.class.cells_subject_type,
          id: self.public_send(self.class.cells_subject_key)
        },
        source: {
          type: self.class.cells_source_type,
          rails_primary_key_id: self.public_send(self.class.primary_key)
        },
      }
    end
  end
end
