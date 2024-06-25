<script>
import { GlAlert, GlModal, GlSprintf } from '@gitlab/ui';
import { s__ } from '~/locale';

export const I18N_WEB_IDE_OAUTH_APPLICATION_CALLOUT = {
  alertTitle: s__(
    'IDE|Editing this application might affect the functionality of the Web IDE. Ensure the configuration meets the following conditions:',
  ),
  alertButtonText: s__('IDE|Restore to default'),
  configurations: [
    s__(
      'IDE|The redirect URI path is %{codeBlockStart}%{pathFormat}%{codeBlockEnd}. An example of a valid redirect URI is %{codeBlockStart}%{example}%{codeBlockEnd}.',
    ),
    s__('IDE|The %{boldStart}Trusted%{boldEnd} checkbox is selected.'),
    s__('IDE|The %{boldStart}Confidential%{boldEnd} checkbox is cleared.'),
    s__('IDE|The %{boldStart}api%{boldEnd} scope is selected.'),
  ],
  modalTitle: s__('IDE|Restore application to default'),
  modalBody: s__(
    'IDE|Are you sure you want to restore this application to its original configuration? All your changes will be lost.',
  ),
  modalPrimaryButton: s__('IDE|Confirm'),
  modalCancel: s__('IDE|Cancel'),
};

export default {
  name: 'WebIdeOAuthApplicationCallout',
  components: {
    GlAlert,
    GlModal,
    GlSprintf,
  },
  inject: ['resetApplicationSettings'],
  data() {
    return {
      isModalVisible: false,
      isLoading: false,
      resetApplicationSettings: this.resetApplicationSettings,
    };
  },
  computed: {
    modalActionPrimary() {
      return {
        text: I18N_WEB_IDE_OAUTH_APPLICATION_CALLOUT.modalPrimaryButton,
        attributes: {
          variant: 'danger',
          id: 'confirm-restore-button',
          disabled: this.isLoading,
        },
      };
    },
    modalActionSecondary() {
      return {
        text: I18N_WEB_IDE_OAUTH_APPLICATION_CALLOUT.modalCancel,
        attributes: {
          disabled: this.isLoading,
        },
      };
    },
  },
  methods: {
    displayModal() {
      this.isModalVisible = true;
    },
    async restoreToDefault() {
      this.isLoading = true;
      try {
        await this.resetApplicationSettings();
        this.isModalVisible = false;
      } finally {
        this.isLoading = false;
        window.location.reload();
      }
    },
  },
  redirectUrlPath: '/-/ide/oauth_redirect/',
  urlOrigin: window.location.origin,
  i18n: I18N_WEB_IDE_OAUTH_APPLICATION_CALLOUT,
};
</script>
<template>
  <div>
    <gl-modal
      v-model="isModalVisible"
      size="sm"
      modal-id="restore-to-default-modal"
      :title="$options.i18n.modalTitle"
      :action-primary="modalActionPrimary"
      :action-secondary="modalActionSecondary"
      @primary="restoreToDefault"
      >{{ $options.i18n.modalBody }}
    </gl-modal>
    <gl-alert
      variant="info"
      :dismissible="false"
      class="gl-my-5"
      :primary-button-text="$options.i18n.alertButtonText"
      @primaryAction="displayModal"
    >
      <p>{{ $options.i18n.alertTitle }}</p>
      <ul class="gl-m-0">
        <li v-for="(message, index) in $options.i18n.configurations" :key="index">
          <gl-sprintf :message="message">
            <template #bold="{ content }">
              <strong>{{ content }}</strong>
            </template>
            <template #codeBlock="{ content }">
              <code>{{
                sprintf(content, {
                  pathFormat: $options.redirectUrlPath,
                  example: `${$options.urlOrigin}${$options.redirectUrlPath}`,
                })
              }}</code>
            </template>
          </gl-sprintf>
        </li>
      </ul>
    </gl-alert>
  </div>
</template>
