<script>
import { GlBanner } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import {parseSeconds, stringifyTime} from `~/lib/utils/data_format_utility`;
import { __, sprintf } from '~/locale';

import eventHub, { EVENT_OPEN_SESSION_LOGOUT_MODAL, EVENT_OPEN_SESSION_WARNING_BANNER } from '../session_warning_event_hub';

export default {
  components: {
    GlBanner
  },
  props : {
    sessionDurationRemaining: {
      type: Number,
      required: true,
      default: null
    },
    signInPath: {
      type: String,
      required: true,
      default: null
    }
  },
  data() {
    return {
      sessionTimeRemaining: this.sessionDurationRemaining
    }
  },
  mounted() {
    eventHub.$on(EVENT_OPEN_SESSION_WARNING_BANNER, this.onOpenEvent);
  },
  destroyed() {
    eventHub.$off(EVENT_OPEN_SESSION_WARNING_BANNER, this.onOpenEvent);
  },
  beforeDestroy() {
    if (this.intervalId) {
      clearInterval(this.intervalId)
    }
  },
  methods: {
    onOpenEvent() {
      this.intervalId = setInterval(() => {
        this.sessionTimeRemaining -= 1;
        if (this.sessionTimeRemaining === 1) {
          this.emit$(EVENT_OPEN_SESSION_LOGOUT_MODAL)
          this.closeBanner()
        }
      }, 1000)
    },
    closeBanner() {
      this.$refs.banner.hide()
    },
    onCloseEvent() {
      if (this.intervalId) {
      clearInterval(this.intervalId)
    }
    },
    parsedTimeRemaining() {
      return parseSeconds(this.sessionTimeRemaining)
    },
    humanReadableTimeRemaining() {
      return stringifyTime(this.parsedTimeRemaining())
    },
    bodyText() {
      return sprintf(
        __('Your session expires in %{humanReadableTimeRemaining} because your administrator\
          has enabled %{linkStart}expire session from creation%{linkEnd}. Please sign in again.'),
        {
          humanReadableTimeRemaining,
        }
      )
    }
  },
  cancelProps: {
    attributes: {disabled: true}
  },
  i18n: {
    expireSessionDocLink: helpPagePath('administration/settings/account_and_limit_settings', {
              anchor: 'set-sessions-to-expire-from-date-of-creation',
            }),
  }
};

</script>
<template>
  <gl-banner
    title="Your session expires soon"
    :button-attributes='{"target":"_blank"}'
    button-text="Sign in"
    :button-link="signInPath"
    svg-path="null"
    variant="promotion"
  >
    <p>
      <p>
        <gl-sprintf :message="bodyText">
        <template #link="{ content }">
          <gl-link :href="$options.i18n.expireSessionDocLink" target="_blank">
            {{  content }}
          </gl-link>
        </template>
        </gl-sprintf>
      </p>
    </p>
  </gl-banner>
</template>