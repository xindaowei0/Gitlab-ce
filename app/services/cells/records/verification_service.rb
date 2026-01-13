# frozen_string_literal: true

module Cells
  module Records
    class VerificationService
      LIMIT = 1000
      RECENT_RECORD_THRESHOLD = 1.hour
      TIMEOUT_IN_SECONDS = 1

      attr_reader :models

      def initialize(models = models_with_claims)
        @claim_service = Gitlab::TopologyServiceClient::ClaimService.instance
        @models = models
      end

      def execute
        models.each do |model_class|
          verify_model_claims(model_class)
        end
      end

      private

      def models_with_claims
        ApplicationRecord.descendants.filter do |model|
          model.try(:cells_claims_attributes) && model.cells_claims_attributes.present?
        end
      end

      def verify_model_claims(model_class)
        model_class.cells_claims_attributes.each do |claim_name, claim_type|
          start_id = 0
          loop do
            bucket_type = claim_type[:type]
            response = @claim_service.list_records(
              source_type: model_class.cells_claims_source_type,
              bucket_type: bucket_type,
              rails_source_id_after: start_id,
              limit: LIMIT,
              deadline: grpc_deadline
            )
            ts_records = response.records
            break if ts_records.empty?

            end_id = local_id(ts_records.last)
            process_records(model_class, bucket_type, claim_name, ts_records, start_id, end_id)

            start_id = end_id
          end

          # Check locally, whatever's left here means missing records in TS.
          # Can be used for backfill too.
          model_class.where('id > ?', start_id).find_in_batches(batch_size: LIMIT) do |local_batch| # rubocop: disable CodeReuse/ActiveRecord -- dynamic model
            to_create = []
            local_batch.each do |record|
              metadata = record.cells_claims_metadata_for(claim_type[:type], record.read_attribute(claim_name))
              to_create << metadata
            end

            begin_update_and_commit(creates: to_create)
          end
        end
      end

      def process_records(model_class, bucket_type, claim_name, ts_records, start_id, end_id)
        mapped_ts_claims = ts_records.index_by { |record| claim_key(record) }
        recent_threshold = Time.current - RECENT_RECORD_THRESHOLD

        model_class.where(id: start_id..end_id).find_in_batches(batch_size: LIMIT) do |local_batch| # rubocop: disable CodeReuse/ActiveRecord -- dynamic model
          missing_ts_claims = []
          local_claims_to_create = []
          ts_claims_to_destroy = []

          local_batch.each do |record|
            # Skip recent records to avoid transient conflicts
            next if record_is_recent?(record, recent_threshold)

            local_metadata = record.cells_claims_metadata_for(bucket_type, record.read_attribute(claim_name))
            ts_claim_record = mapped_ts_claims.delete(claim_key_from_metadata(local_metadata))
            ts_metadata = metadata_from_record(ts_claim_record)

            if !ts_claim_record
              missing_ts_claims << local_metadata
            elsif !claim_records_match?(local_metadata, ts_metadata)
              next if ts_claim_is_recent?(ts_claim_record, recent_threshold)

              local_claims_to_create << local_metadata
              ts_claims_to_destroy << ts_metadata
            end
          end

          begin_update_and_commit(creates: missing_ts_claims) if missing_ts_claims.present?

          if local_claims_to_create.present? || ts_claims_to_destroy.present?
            begin_update_and_commit(creates: local_claims_to_create, destroys: ts_claims_to_destroy)
          end
        end

        # Remaining hash entries are extra TS claims
        extra_ts_claims = mapped_ts_claims.values.reject { |ts_claim| ts_claim_is_recent?(ts_claim, recent_threshold) }
        begin_update_and_commit(destroys: extra_ts_claims) if extra_ts_claims.present?
      end

      def begin_update_and_commit(creates: [], destroys: [])
        # Use standard BeginUpdate/CommitUpdate pattern
        response = @claim_service.begin_update(
          Gitlab::Cells::TopologyService::Claims::V1::BeginUpdateRequest.new(
            cell_id: @claim_service.cell_id,
            create_records: creates,
            destroy_records: destroys
          )
        )

        # Immediate commit (no local DB changes for verification)
        @claim_service.commit_update(response.lease_uuid.value)

        Gitlab::AppLogger.info "Updated: #{creates.size} creates, #{destroys.size} destroys"
      rescue GRPC::BadStatus => e
        Gitlab::ErrorTracking.log_exception(e)
      end

      def claim_records_match?(local_metadata, ts_metadata)
        local_metadata == ts_metadata
      end

      def record_is_recent?(record, recent_threshold)
        record.created_at > recent_threshold
      end

      def ts_claim_is_recent?(ts_claim, recent_threshold)
        ts_claim.created_at.to_time > recent_threshold
      end

      def local_id(ts_record)
        ts_record.metadata.source.rails_primary_key_id
      end

      def claim_key(ts_record)
        bucket_type_int = Gitlab::Cells::TopologyService::Claims::V1::Bucket::Type.const_get(
          ts_record.metadata.bucket.type, false)
        # Unique identifier for hash lookups
        "#{bucket_type_int}/#{ts_record.metadata.bucket.value}"
      end

      def claim_key_from_metadata(metadata)
        "#{metadata[:bucket][:type]}/#{metadata[:bucket][:value]}"
      end

      # Convert record from protobuf format to metadata hash
      def metadata_from_record(record)
        return {} if record.nil?

        {
          bucket: {
            type: Gitlab::Cells::TopologyService::Claims::V1::Bucket::Type.const_get(record.metadata.bucket.type,
              false),
            value: record.metadata.bucket.value
          },
          subject: {
            type: Gitlab::Cells::TopologyService::Claims::V1::Subject::Type.const_get(record.metadata.subject.type,
              false),
            id: record.metadata.subject.id
          },
          source: {
            type: Gitlab::Cells::TopologyService::Claims::V1::Source::Type.const_get(record.metadata.source.type,
              false),
            rails_primary_key_id: record.metadata.source.rails_primary_key_id
          }
        }
      end

      def grpc_deadline
        GRPC::Core::TimeConsts.from_relative_time(TIMEOUT_IN_SECONDS)
      end
    end
  end
end
