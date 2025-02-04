# frozen_string_literal: true

module Members
  class InviteAcceptedMailer < ApplicationMailer
    helper EmailsHelper

    helper_method :member_source, :member, :user

    layout 'mailer'

    def email
      return unless valid_to_email?

      mail_with_locale(
        to: member.created_by.notification_email_for(member_source.notification_group),
        subject: EmailsHelper.subject_with_suffix(['Invitation accepted'])
      )
    end

    private

    delegate :source, to: :member, prefix: true
    delegate :user, to: :member

    def valid_to_email?
      return true if member.present? && member.created_by
      return false if member_source.is_a?(Project) && !member.notifiable?(:subscription)

      Gitlab::AppLogger.info('Tried to send an email acceptance for an invalid member.') if member.blank?

      false
    end

    def member
      params[:member]
    end
  end
end
