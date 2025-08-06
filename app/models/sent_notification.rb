# frozen_string_literal: true

class SentNotification < ApplicationRecord
  include EachBatch

  INVALID_NOTEABLE = Class.new(StandardError)
  REPLY_KEY_TIME_ZONE = 'UTC'
  INTEGER_CONVERT_BASE = 36
  BASE36_REGEX = /[0-9a-z]/
  # Email reply key is in the form: <base36-4-digit-year>-<base36-month-int>-<16-byte-base64-key>-<base36-64-bit-int>
  PARTITIONED_REPLY_KEY_REGEX = %r{
    (?<year>#{BASE36_REGEX}{1,3})-(?<month>#{BASE36_REGEX}{1})-(?<reply_key>[0-9a-zA-z\-_]{22})
    -(?<id>#{BASE36_REGEX}{1,13})
  }x
  LEGACY_REPLY_KEY_REGEX = /(?<legacy_key>[a-f\d]{32})/
  FULL_REPLY_KEY_REGEX = /(?:(#{LEGACY_REPLY_KEY_REGEX})|(#{PARTITIONED_REPLY_KEY_REGEX}))/

  belongs_to :project
  belongs_to :noteable, polymorphic: true # rubocop:disable Cop/PolymorphicAssociations
  belongs_to :recipient, class_name: "User"
  belongs_to :issue_email_participant
  belongs_to :namespace

  validates :recipient, :namespace_id, presence: true
  validates :reply_key, presence: true, uniqueness: true
  validates :noteable_id, presence: true, unless: :for_commit?
  validates :commit_id, :project, presence: true, if: :for_commit?
  validates :in_reply_to_discussion_id, format: { with: /\A\h{40}\z/, allow_nil: true }
  validate :note_valid

  before_validation :ensure_sharding_key

  scope :for_month, ->(year, month) {
    next_month = Integer(month) + 1
    next_year = Integer(year)

    if next_month > 12
      next_month = 1
      next_year += 1
    end

    sql = <<~SQL
      "sent_notifications"."created_at" >= make_timestamptz(:year, :month, 1, 0, 0, 0, 'UTC')
        AND "sent_notifications"."created_at" < make_timestamptz(:next_year, :next_month, 1, 0, 0, 0, 'UTC')
    SQL

    where(sql, year: year, month: month, next_year: next_year, next_month: next_month)
  }

  class << self
    def reply_key
      if Feature.enabled?(:sent_notifications_partitioned_reply_key, :instance)
        SecureRandom.urlsafe_base64(16)
      else
        SecureRandom.hex(16)
      end
    end

    def for(reply_key)
      return find_by(reply_key: reply_key) if Feature.disabled?(:sent_notifications_partitioned_reply_key, :instance)

      matches = FULL_REPLY_KEY_REGEX.match(reply_key)
      return unless matches

      if matches[:reply_key]
        id = matches[:id].to_i(INTEGER_CONVERT_BASE)
        year = matches[:year].to_i(INTEGER_CONVERT_BASE)
        month = matches[:month].to_i(INTEGER_CONVERT_BASE)

        for_month(year, month).find_by(id: id, reply_key: matches[:reply_key])
      else
        find_by(reply_key: matches[:legacy_key])
      end
    end

    def record(noteable, recipient_id, attrs = {})
      noteable_id = nil
      commit_id = nil
      if noteable.is_a?(Commit)
        commit_id = noteable.id
      else
        noteable_id = noteable.id
      end

      attrs.reverse_merge!(
        project: noteable.project,
        recipient_id: recipient_id,
        reply_key: self.reply_key,

        noteable_type: noteable.class.name,
        noteable_id: noteable_id,
        commit_id: commit_id
      )

      # Non-sticky write is used as `.record` is only used in ActionMailer
      # where there are no queries to SentNotification.
      ::Gitlab::Database::LoadBalancing::SessionMap.current(load_balancer).without_sticky_writes do
        create(attrs)
      end
    end

    def record_note(note, recipient_id, attrs = {})
      attrs[:in_reply_to_discussion_id] = note.discussion_id if note.part_of_discussion? || note.can_be_discussion_note?

      record(note.noteable, recipient_id, attrs)
    end
  end

  def partitioned_reply_key
    return reply_key if Feature.disabled?(:sent_notifications_partitioned_reply_key, :instance)
    return reply_key unless persisted?

    created_at_utc = created_at.in_time_zone(REPLY_KEY_TIME_ZONE)
    year = created_at_utc.year.to_s(INTEGER_CONVERT_BASE)
    month = created_at_utc.month.to_s(INTEGER_CONVERT_BASE)
    encoded_id = id.to_s(INTEGER_CONVERT_BASE)

    "#{year}-#{month}-#{reply_key}-#{encoded_id}"
  end

  def unsubscribable?
    !(for_commit? || for_snippet?)
  end

  def for_commit?
    noteable_type == "Commit"
  end

  def for_snippet?
    noteable_type.end_with?('Snippet')
  end

  def noteable
    if for_commit?
      begin
        project.commit(commit_id)
      rescue StandardError
        nil
      end
    else
      super
    end
  end

  def to_param
    partitioned_reply_key
  end

  def create_reply(message, external_author = nil, dryrun: false)
    klass = dryrun ? Notes::BuildService : Notes::CreateService
    params = reply_params.merge(
      note: message
    )

    params[:external_author] = external_author if external_author.present?

    klass.new(self.project,
      self.recipient,
      params
    ).execute
  end

  private

  def ensure_sharding_key
    self.namespace_id = namespace_id_from_noteable
  end

  def namespace_id_from_noteable
    case noteable
    when DesignManagement::Design, Issue
      noteable.namespace_id
    when MergeRequest, ProjectSnippet
      noteable.project.project_namespace_id
    when Commit
      project&.project_namespace_id
    when WikiPage::Meta
      noteable.namespace_id || noteable.project.project_namespace_id
    else
      # Raising an error here to make sure that the correct sharding key is set if support
      # for a new `noteable_type` is added.
      raise(
        INVALID_NOTEABLE,
        _("%{noteable_type} is not supported") % { noteable_type: noteable_type }
      )
    end
  end

  def reply_params
    {
      noteable_type: self.noteable_type,
      noteable_id: self.noteable_id,
      commit_id: self.commit_id,
      in_reply_to_discussion_id: self.in_reply_to_discussion_id
    }
  end

  def note_valid
    note = create_reply('Test', dryrun: true)

    unless note.valid?
      self.errors.add(
        :base, _("Note parameters are invalid: %{errors}") %
          { errors: note.errors.full_messages.to_sentence }
      )
    end
  end
end

SentNotification.prepend_mod
