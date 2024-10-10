require 'gitlab/cells/topology_service'

module CellsUniqueness
  extend ActiveSupport::Concern

  class CellClusterUniquenessValidator < ActiveModel::Validator
    def validate(record)
      attributes = options[:attributes]
      attributes.each do |attribute|
        if record.changed.include?(attribute.to_s)
          claim_response = record.validate_claim({attribute: attribute, options: options})
          if claim_response
            record.errors.add(attribute, :taken)
          end
        end
      end
    end
  end

  class_methods do
    def cell_cluster_unique_attributes(*attributes, **options)
      validates_with CellClusterUniquenessValidator, attributes: attributes, **options

      attributes.each do |attribute|
        before_validation do
          @_claim_changed_attributes ||= []
          @_claim_changed_attributes << { attribute: attribute, options: options } if attribute_changed?(attribute)
        end

        # before_save do
        #   @_claim_changed_attributes ||= []
        #   @_claim_changed_attributes << { attribute: attribute, options: options } if attribute_changed?(attribute)
        # end

        # before_destroy do
        #   @_claim_on_destroy_attributes ||= []
        #   @_claim_on_destroy_attributes << { attribute: attribute, options: options }
        # end
      end

      # We need to make sure that this callback is called only once per object
      # if we have cell_cluster_unique_attributes called twice
      after_validation do
        @_claim_changed_attributes.clear
      end

      # We need to make sure that this callback is called only once per object
      # if we have cell_cluster_unique_attributes called twice
      # after_save do
      #   @_claim_changed_attributes.each do |attribute_object|
      #     claim_unique_attribute(attribute_object)
      #   end
      #   @_claim_changed_attributes.clear
      # end

      # after_destroy do
      #   @_claim_on_destroy_attributes.each do |attribute_object|
      #     delete_claim_unique_attribute(attribute_object)
      #   end
      #   @_claim_on_destroy_attributes.clear
      # end
    end
  end

  included do
    def validate_claim(attribute_object)
      attribute = attribute_object[:attribute]
      value = self.send(attribute)

      service = Gitlab::TopologyServiceClient::ClaimService.new(self, attribute)
      service.create_claim(dry_run: true)
      #begin
      #  claim_service.get_claim(request, claim_metadata)
      #rescue GRPC::NotFound => err
      #  return nil
      #end
    end

    def get_claims
      # TODO
    end

    def delete_claim_unique_attribute(attribute_object)
      attribute_name = attribute_object[:attribute]

      begin
        value = self.send(attribute_name)

        destroy_claim_request = Gitlab::Cells::DestroyClaimRequest.new(
          claim_type: claim_type(attribute_object),
          claim_name: value
        )
        response = claim_service.destroy_claim(destroy_claim_request, claim_metadata)
        puts response.inspect
      rescue GRPC::Unknown => err
        puts "ERROR"
        puts err.inspect
        #self.errors.add(attribute_name, :taken)
        #raise ActiveRecord::Rollback
      end
    end

    def claim_unique_attribute(attribute_object)
      begin
        claim_request = claim_unique_attribute_request(attribute_object)
        claim_service.create_claim(claim_request, claim_metadata)
      rescue GRPC::Unknown
        self.errors.add(attribute_name, :taken)
        raise ActiveRecord::Rollback
      end
    end

    def claim_unique_attribute_request(attribute_object)
      attribute_name = attribute_object[:attribute]
      value = self.send(attribute_name)

      Gitlab::Cells::CreateClaimRequest.new(
        claim_type: claim_type(attribute_object),
        claim_value: value,
        owner_type: owner_type(attribute_object),
        owner_id: self.id, # Needs to adapt to primary key column id
        database_table: database_table(attribute_object), # change later
        database_id: self.id # Needs to adapt to primary key column id
      )
    end

    def claim_service
      @claim_service ||= Gitlab::Cells::ClaimService::Stub.new('127.0.0.1:8090', :this_channel_is_insecure)
    end

    def claim_metadata
      cell_name = ENV.fetch('GITLAB_CELL_NAME', 'unknown-cell')
      Gitlab::Cells.build_metadata(cell_name: cell_name)
    end

    def claim_type(attribute_object)
      attribute_object[:options][:claim_type]
    end

    def owner_type(attribute_object)
      owner_type = attribute_object[:options][:owner_type]
      if owner_type.is_a?(Proc)
        owner_type.call(self)
      else
        owner_type
      end
    end

    def database_table(attribute_object)
      # Change later
      Gitlab::Cells::DatabaseTable::UnknownTable
    end
  end
end