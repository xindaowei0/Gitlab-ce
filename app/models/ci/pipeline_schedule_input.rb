# frozen_string_literal: true

module Ci
  class PipelineScheduleInput < Ci::ApplicationRecord
    belongs_to :pipeline_schedule

    validates :key, presence: true, uniqueness: { scope: :pipeline_schedule_id }

    attr_encrypted :value,
      mode: :per_attribute_iv,
      key: Settings.attr_encrypted_db_key_base_32,
      algorithm: 'aes-256-gcm',
      encode: false,
      encode_iv: false
  end
end
