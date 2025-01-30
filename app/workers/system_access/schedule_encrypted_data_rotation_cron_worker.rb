# frozen_string_literal: true

module SystemAccess
  class ScheduleEncryptedDataRotationCronWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- does not perform work scoped to a context

    MultipleDifferentKeysForAttrEncrypted = Class.new(StandardError)

    urgency :low
    idempotent!
    deduplicate :until_executed, including_scheduled: true
    feature_category :system_access
    data_consistency :sticky

    RECORDS_LIMIT = 100
    REDIS_EXPIRATION_TIME = 2.hours.to_i
    QUEUE_KEY = 'system_access_encrypted_data_rotation_records_queue{}'

    def perform
      return if Feature.disabled?(:encrypted_data_rotation, :instance, type: :beta)

      models_with_encrypted_attributes.each do |model|
        record_ids = model.where.not(encryption_key_id: current_key_id).limit(RECORDS_LIMIT).pluck(:id) # rubocop:disable CodeReuse/ActiveRecord: -- We need it.
        records = Array.new(record_ids.size, model.name).zip(record_ids)
        queue_records_for_processing(records)
      end

      SystemAccess::EncryptedDataRotationWorker.perform_with_capacity
    end

    private

    def all_models
      @all_models ||= ApplicationRecord.descendants
    end

    def models_with_encrypted_attributes
      all_models.select { |d| d.attr_encrypted_attributes.present? }
    end

    def current_key_id(model)
      key_definitions = model.attr_encrypted_attributes.each_with_object(Set.new) do |(_attr, opts), memo|
        memo.add(opts[:key])
      end
      raise MultipleDifferentKeysForAttrEncrypted unless key_definitions.one?

      current_key = Array(key_definitions.last).last

      Gitlab::CryptoHelper.key_id(current_key)
    end

    def queue_records_for_processing(records)
      return if records.empty?

      with_redis do |redis|
        redis.pipelined do |pipeline|
          pipeline.rpush(QUEUE_KEY, records)
        end
      end
    end

    def with_redis(&)
      Gitlab::Redis::SharedState.with(&) # rubocop:disable CodeReuse/ActiveRecord -- not AR
    end
  end
end
