<script>
import { GlModal } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { refreshCurrentPage } from '~/lib/utils/url_utility';
import { __, s__ } from '~/locale';
import { INTERVAL_SESSION_MODAL } from '../constants';

export default {
  components: {
    GlModal,
  },
  props: {
    message: {
      type: String,
      default: s__(
        'SessionExpire|Your session has expired. Please, reload the page and sign in again, if necessary.',
      ),
      required: false,
    },
    sessionTimeout: {
      type: Number,
      required: true,
    },
    title: {
      type: String,
      default: s__('SessionExpire|Your session has expired'),
      required: false,
    },
  },
  data() {
    return {
      expirationTimestamp: Date.now() + this.sessionTimeout,
      intervalId: null,
      modalId: uniqueId('expire-session-modal-'),
      showModal: false,
    };
  },
  async created() {
    this.intervalId = setInterval(this.checkStatus, INTERVAL_SESSION_MODAL);
    document.addEventListener('visibilitychange', this.onDocumentVisible);
  },
  beforeDestroy() {
    this.clearEvents();
  },
  methods: {
    clearEvents() {
      if (this.intervalId) {
        clearInterval(this.intervalId);
        document.removeEventListener('visibilitychange', this.onDocumentVisible);
        this.intervalId = null;
      }
    },
    checkStatus() {
      if (Date.now() >= this.expirationTimestamp) {
        this.showModal = true;
        this.clearEvents();
      }
    },
    onDocumentVisible() {
      if (document.visibilityState === 'visible') {
        this.checkStatus();
      }
    },
    reload() {
      refreshCurrentPage();
    },
  },
  reload: { text: __('Reload page') },
  cancel: { text: __('Cancel') },
};
</script>

<template>
  <gl-modal
    v-model="showModal"
    :modal-id="modalId"
    :title="title"
    :action-primary="$options.reload"
    :action-cancel="$options.cancel"
    aria-live="assertive"
    @primary="reload"
  >
    {{ message }}
  </gl-modal>
</template>
