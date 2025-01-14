# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- Not sure yet
# rubocop:disable Gitlab/NamespacedClass -- Not sure yet
class EncryptionKey < ApplicationRecord
  validates :key_type, :fingerprint, :status, presence: true

  enum :key_type, {
    db_key_base: 0,
    active_record_encryption_primary_key: 1,
    active_record_encryption_deterministic_key: 2
  }

  STATUSES = {
    inactive: 0,
    active: 1,
    retired: 2,
    removed: 3
  }.freeze

  UnknownKeyType = Class.new(StandardError)

  scope :inactive, -> { where(status: STATUSES[:inactive]) }
  scope :active, -> { where(status: STATUSES[:active]) }

  state_machine :status, initial: :inactive do
    state :inactive, value: 0
    state :active, value: 1
    state :retired, value: 2
    state :removed, value: 3

    event :activate do
      transition inactive: :active, if: :no_fingerprint_conflict?
    end

    event :retire do
      transition %i[inactive active] => :retired, if: :not_used?
    end

    event :remove do
      transition %i[inactive active retired] => :removed
    end

    before_transition on: :activate do |key|
      key.activated_at = Time.current
    end

    before_transition on: :retire do |key|
      key.retired_at = Time.current
    end

    before_transition on: :remove do |key|
      key.removed_at = Time.current
    end
  end

  def self.non_removed_key_exist?(key_type:, key:)
    where.not(status: STATUSES[:removed]).where(fingerprint: key_fingerprint(key_type: key_type, key: key)).exists?
  end

  def self.key_fingerprint(key_type:, key:)
    case key_type.to_sym
    when :db_key_base
      ActiveRecord::Encryption::Key.new(key).id
    when :active_record_encryption_primary_key
      GitlabPrimaryKeyProvider.new(key).last_key_fingerprint
    when :active_record_encryption_deterministic_key
      GitlabDeterministicKeyProvider.new(key).last_key_fingerprint
    else
      raise UnknownKeyType, "Unknown key_type: #{key_type}"
    end
  end

  def self.latest_inactive_key_for_type(key_type)
    inactive.where(key_type: key_type).order(id: :desc).limit(1).first
  end

  def self.latest_active_key_for_type(key_type)
    active.where(key_type: key_type).order(id: :desc).limit(1).first
  end

  def self.active_keys_fingerprints_for_type(key_type)
    active.where(key_type: key_type).order(id: :asc).limit(10).pluck(:fingeprint)
  end

  def self.current_db_key_base_encryption_key_fingerprint
    active.where(key_type: :db_key_base).order(activated_at: :desc).limit(1).pick(:fingerprint)
  end

  def self.find_key_from_fingerprint(fingerprint)
    Settings.attr_encrypted_db_key_base_32.find do |key|
      ActiveRecord::Encryption::Key.new(key).id == fingerprint
    end
  end

  def self.current_db_key_base_encryption_key
    find_key_from_fingerprint(current_db_key_base_encryption_key_fingerprint)
  end

  def self.current_db_key_base_decryption_keys(record = nil)
    if record && record.respond_to?(:encryption_key_fingerprint)
      [find_key_from_fingerprint(record.encryption_key_fingerprint)]
    else
      # Select the first key for each fingerprint in normal order (i.e. old to new), to avoid conflicting keys.
      # This allows decryption to use a key that's not yet `active` in the case it became active in another process
      # and data already started to be encrypted with the newly active key. In that case, decryption should be possible
      # right away (i.e. we cannot cache decryption keys otherwise we'd have decryption errors until the cache is
      # expired).
      existing_fingerprints = Set.new
      Settings.attr_encrypted_db_key_base_32.each_with_object([]) do |key, memo|
        fingerprint = ActiveRecord::Encryption::Key.new(key).id
        next if existing_fingerprints.include?(fingerprint)

        existing_fingerprints.add(fingerprint)
        memo << key
      end
    end
  end

  def no_fingerprint_conflict?
    active_keys_fingerprints_for_type(key_type).exclude(fingerprint)
  end

  def not_used?
    true
  end
end
# rubocop:enable Gitlab/BoundedContexts
# rubocop:enable Gitlab/NamespacedClass
