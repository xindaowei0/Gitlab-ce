# frozen_string_literal: true

FactoryBot.define do
  factory :encryption_key, class: 'EncryptionKey' do
    key_type { EncryptionKey.key_types.first }
    sequence(:fingerprint) { |n| "abc#{n}" }
    status { 0 }
  end
end
