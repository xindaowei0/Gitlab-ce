<script>
import { GlAlert, GlToggle } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { __, s__ } from '~/locale';
import { IDENTITY_VERIFICATION_REQUIRED_ERROR } from '~/projects/settings/constants';

const DEFAULT_ERROR_MESSAGE = __('An error occurred while updating the configuration.');
const REQUIRES_IDENTITY_VERIFICATION_TEXT = s__(
  `IdentityVerification|Before you can use GitLab-hosted runners, we need to verify your account.`,
);

export default {
  i18n: {
    REQUIRES_IDENTITY_VERIFICATION_TEXT,
  },
  components: {
    GlAlert,
    GlToggle,
    IdentityVerificationRequiredAlert: () =>
      import('ee_component/vue_shared/components/pipeline_account_verification_alert.vue'),
  },
  props: {
    isEnabled: {
      type: Boolean,
      required: true,
    },
    updatePath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      isLoading: false,
      isGroupRunnerEnabled: this.isEnabled,
      errorMessage: null,
    };
  },
  computed: {
    identityVerificationRequiredError() {
      return this.errorMessage === IDENTITY_VERIFICATION_REQUIRED_ERROR;
    },
    genericError() {
      return this.errorMessage && this.errorMessage !== IDENTITY_VERIFICATION_REQUIRED_ERROR;
    },
  },
  methods: {
    toggleGroupRunners() {
      this.isLoading = true;
      this.errorMessage = null;

      axios
        .post(this.updatePath)
        .then(() => {
          this.isLoading = false;
          this.isGroupRunnerEnabled = !this.isGroupRunnerEnabled;
        })
        .catch((error) => {
          this.isLoading = false;
          this.errorMessage = error.response?.data?.error || DEFAULT_ERROR_MESSAGE;
        });
    },
  },
};
</script>

<template>
  <div>
    <section class="gl-mt-5">
      <identity-verification-required-alert
        v-if="identityVerificationRequiredError"
        :title="$options.i18n.REQUIRES_IDENTITY_VERIFICATION_TEXT"
        class="gl-mb-5"
      />

      <gl-alert
        v-if="genericError"
        data-testid="error-alert"
        variant="danger"
        :dismissible="false"
        class="gl-mb-5"
      >
        {{ errorMessage }}
      </gl-alert>

      <gl-toggle
        ref="groupRunnersToggle"
        :is-loading="isLoading"
        :label="__('Enable group runners for this project')"
        :value="isGroupRunnerEnabled"
        data-testid="toggle-group-runners"
        @change="toggleGroupRunners"
      />
    </section>
  </div>
</template>
