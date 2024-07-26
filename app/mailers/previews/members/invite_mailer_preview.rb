# frozen_string_literal: true

module Members
  class InviteMailerPreview < ActionMailer::Preview
    def initial_email
      Members::InviteMailer.initial_email(Member.last, '1234').message
    end

    def first_reminder_email
      Members::InviteMailer.reminder_email(Member.not_accepted_invitations.with_created_by.last, '1234', 0).message
    end

    def second_reminder_email
      Members::InviteMailer.reminder_email(Member.not_accepted_invitations.with_created_by.last, '1234', 1).message
    end

    def last_reminder_email
      Members::InviteMailer.reminder_email(Member.not_accepted_invitations.with_created_by.last, '1234', 2).message
    end
  end
end
