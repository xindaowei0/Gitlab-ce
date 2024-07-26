# frozen_string_literal: true

module Members
  class InviteMailer < ApplicationMailer
    include SafeFormatHelper

    helper EmailsHelper
    helper AvatarsHelper

    helper_method :member_source, :member, :invited_to_description, :reminder_salutation, :reminder_body

    layout 'unknown_user_mailer'

    INITIAL_INVITE = 'initial_email'

    def initial_email(member, token)
      @member = member
      @token = token

      return unless member_exists?

      Gitlab::Tracking.event(self.class.name, 'invite_email_sent', label: 'invite_email', property: member.id.to_s)

      mail_with_locale(
        to: member.invite_email, subject: EmailsHelper.subject_with_suffix([email_subject_text]), **email_headers
      )
    end

    def reminder_email(member, token, reminder_index)
      @member = member
      @token = token
      @reminder_index = reminder_index

      return unless member_exists? && member.created_by && member.invite_to_unknown_user?

      subjects = {
        0 => s_("InviteReminderEmail|%{inviter}'s invitation to GitLab is pending"),
        1 => s_('InviteReminderEmail|%{inviter} is waiting for you to join GitLab'),
        2 => s_('InviteReminderEmail|%{inviter} is still waiting for you to join GitLab')
      }

      subject_line = subjects[reminder_index] % { inviter: member.created_by.name }

      mail_with_locale(to: member.invite_email, subject: EmailsHelper.subject_with_suffix([subject_line]))
    end

    private

    attr_reader :token, :member, :reminder_index

    def member_source
      member.source
    end

    def email_subject_text
      if member.created_by
        safe_format(
          s_('MemberInviteEmail|%{member_name} invited you to join GitLab'),
          member_name: member.created_by.name)

      else
        safe_format(
          s_('MemberInviteEmail|Invitation to join the %{project_or_group} %{project_or_group_name}'),
          project_or_group: member_source.human_name, project_or_group_name: member_source.model_name.singular)

      end
    end

    def email_headers
      if Gitlab::CurrentSettings.mailgun_events_enabled?
        {
          'X-Mailgun-Tag' => ::Members::Mailgun::INVITE_EMAIL_TAG,
          'X-Mailgun-Variables' => { ::Members::Mailgun::INVITE_EMAIL_TOKEN_KEY => token }.to_json
        }
      else
        {}
      end
    end

    def member_exists?
      Gitlab::AppLogger.info('Tried to send an email invitation for a non existent member.') if member.blank?

      member.present?
    end

    def invited_to_description(source)
      default_description =
        case source
        when Project
          s_(
            'InviteEmail|Projects are used to host and collaborate on code, track issues, and continuously build, ' \
              'test, and deploy your app with built-in GitLab CI/CD.'
          )
        when Group
          s_(
            'InviteEmail|Groups assemble related projects together and grant members access to several projects at ' \
              'once.'
          )
        end

      (source.description || default_description).truncate(200, separator: ' ')
    end

    def reminder_salutation(reminder_index, format: nil)
      case reminder_index
      when 0
        s_('InviteReminderEmail|Invitation pending')
      when 1
        if format == :html
          wave_emoji_tag = Gitlab::Emoji.gl_emoji_tag(TanukiEmoji.find_by_alpha_code('wave'))
          s_('InviteReminderEmail|Hey there %{wave_emoji}').html_safe % { wave_emoji: wave_emoji_tag }
        else
          s_('InviteReminderEmail|Hey there!')
        end
      when 2
        s_('InviteReminderEmail|In case you missed it...')
      end
    end

    def reminder_body(member, reminder_index, format: nil)
      options = {
        inviter: EmailsHelper.sanitize_name(member.created_by.name),
        strong_start: '',
        strong_end: '',
        project_or_group_name: member_source.human_name,
        project_or_group: member_source.model_name.singular,
        role: member.human_access.downcase
      }

      if format == :html
        options.merge!(
          inviter: (
            ActionController::Base.helpers.link_to member.created_by.name, user_url(member.created_by)
          ).html_safe,
          strong_start: '<strong>'.html_safe,
          strong_end: '</strong>'.html_safe
        )
      end

      options[:invitation_age] = (Date.current - member.created_at.to_date).to_i if reminder_index == 2
      body = reminder_body_text(reminder_index)

      (format == :html ? ERB::Util.html_escape(body) : body) % options
    end

    def reminder_body_text(reminder_index)
      case reminder_index
      when 0
        s_(
          'InviteReminderEmail|%{inviter} is waiting for you to join the ' \
            '%{strong_start}%{project_or_group_name}%{strong_end} %{project_or_group} as a %{role}.'
        )
      when 1
        s_(
          'InviteReminderEmail|This is a friendly reminder that %{inviter} invited you to join the ' \
            '%{strong_start}%{project_or_group_name}%{strong_end} %{project_or_group} as a %{role}.'
        )
      when 2
        s_(
          "InviteReminderEmail|It's been %{invitation_age} days since %{inviter} invited you to join the " \
            "%{strong_start}%{project_or_group_name}%{strong_end} %{project_or_group} as a %{role}. " \
            "What would you like to do?"
        )
      end
    end
  end
end
