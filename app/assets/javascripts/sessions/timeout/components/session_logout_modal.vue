<script>
import { GlModal } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { __ } from '~/locale';

import eventHub, { EVENT_OPEN_SESSION_LOGOUT_MODAL } from '../session_warning_event_hub';


export default {
  components: {
    GlModal
  },
  props : {
    signInPath : {
      type: String,
      required: true,
    }
  },
  mounted() {
    eventHub.$on(EVENT_OPEN_SESSION_LOGOUT_MODAL, this.onOpenEvent);
  },
  destroyed() {
    eventHub.$off(EVENT_OPEN_SESSION_LOGOUT_MODAL, this.onOpenEvent);
  },
  methds: {
    onOpenEvent() {
      this.openModal();
    },
    openModal() {
      this.$refs.modal.show();
    }
  },
  primaryProps: {
    text: this.$options.i18n.signIn,
    attributes: {
      href: this.signInPath
    }
  },
  cancelProps: {
    attributes: {disabled: true}
  },
  secondaryProps: {
    attributes: {disabled: true}
  },
  i18n: {
    bodyText: __(`Your session has expired because your administrator
        has enabled %{linkStart}expire session from creation%{linkEnd}. Please sign in again.`),
    expireSessionDocLink: helpPagePath('administration/settings/account_and_limit_settings', {
              anchor: 'set-sessions-to-expire-from-date-of-creation',
            }),
    signIn: __('Sign in'),
  }
};
</script>
<template>
  <gl-modal
      modal-id="session-logout-modal"
      :title="__('Your session has expired')"
      :action-primary="primaryProps"
      :action-secondary="secondaryProps"
      :action-cancel="cancelProps"
      visible
      :scrollable="false"
      no-fade=""
  >
    <p>
      <gl-sprintf :message="options.i18n.bodyText">
        <template #link="{ content }">
          <gl-link :href="$options.i18n.expireSessionDocLink" target="_blank">
            {{  content }}
          </gl-link>
        </template>
      </gl-sprintf>
    </p>
  </gl-modal>
</template>
