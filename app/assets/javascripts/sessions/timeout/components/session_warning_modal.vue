<script>
import { GlModal } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { __, s__, sprintf } from '~/locale';
import {parseSeconds, stringifyTime} from `~/lib/utils/data_format_utility`;

import eventHub, { EVENT_OPEN_SESSION_LOGOUT_MODAL, EVENT_OPEN_SESSION_WARNING_BANNER } from '../session_warning_event_hub';

export default {
  components: {
    GlModal,
    GlSprintf,
    GlButton,
    GlLink,
  },
  props : {
    data: {
      type: Object,
      required: true,
      default: null
    }
  },
  data() {
    return {
      sessionTimeRemaining: this.data.sessionDurationRemaining,
      signInPath: this.data.signInPath
    }
  },
  computed: {
    parsedTimeRemaining() {
      return parseSeconds(this.sessionTimeRemaining)
    },
    humanReadableTimeRemaining() {
      return stringifyTime(this.parsedTimeRemaining())
    },
    bodyText() {
      return sprintf(
        __(`Your session expires in %{humanReadableTimeRemaining} because your administrator
          has enabled %{linkStart}expire session from creation%{linkEnd}. Save your work and sign in again.`),
        {
          humanReadableTimeRemaining,
        }
      );
    }
  },
  created() {
    this.startCountdown();
  },
  beforeDestroy() {
    if (this.intervalId) {
      clearInterval(this.intervalId)
    }
  },
  methods: {
    startCountdown() {
      this.intervalId = setInterval(() => {
        this.sessionTimeRemaining -= 1;
        if (this.sessionTimeRemaining === 1) {
          this.emit$(EVENT_OPEN_SESSION_LOGOUT_MODAL)
          this.closeModal()
        }
      }, 1000)
    },
    secondaryAction() {
      eventHub.$emit(EVENT_OPEN_SESSION_WARNING_BANNER, {
        sessionTimeRemaining,
        signInPath
      });
      this.closeModal();
    },
    closeModal() {
      this.$refs.modal.hide();
    }
  },
  primaryProps: {
    text: this.$options.i18n.signIn,
    attributes: {
      href: this.data.signInPath
    }
  },
  cancelProps: {
    attributes: {text: true}
  },
  secondaryProps: {
    text: __("Continue working")
  },
  i18n: {
    expireSessionDocLink: helpPagePath('administration/settings/account_and_limit_settings', {
              anchor: 'set-sessions-to-expire-from-date-of-creation',
            }),
    signIn: __('Sign in'),
  }
};
</script>
<template>
  <gl-modal
      modal-id="session-timeout-warning-modal"
      :title="s__('Your session expires soon')"
      :actionPrimary="primaryProps"
      :actionSecondary="secondaryProps"
      :actionCancel="cancelProps"
      @secondary="secondaryAction"
  >
    <p>
      <gl-sprintf :message="bodyText">
        <template #link="{ content }">
          <gl-link :href="$options.i18n.expireSessionDocLink" target="_blank">
            {{  content }}
          </gl-link>
        </template>
      </gl-sprintf>
    </p>
  </gl-modal>
</template>
