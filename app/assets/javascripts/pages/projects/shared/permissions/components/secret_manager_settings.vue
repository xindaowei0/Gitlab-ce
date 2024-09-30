<script>
import { GlToggle } from '@gitlab/ui';
import { s__ } from '~/locale';
import {
  ACTION_ENABLE_SECRET_MANAGER,
  SECRET_MANAGER_STATUS_ACTIVE,
  SECRET_MANAGER_STATUS_INACTIVE,
  SECRET_MANAGER_STATUS_PROVISIONING,
} from 'ee/ci/secrets/constants';
import enableSecretManagerMutation from 'ee/ci/secrets/graphql/mutations/enable_secret_manager.mutation.graphql';
import getSecretManagerStatusQuery from 'ee/ci/secrets/graphql/queries/get_secret_manager_status.query.graphql';

export const POLL_INTERVAL = 2000;

export default {
  components: {
    GlToggle,
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      action: null,
      hasError: false,
      secretManagerStatus: SECRET_MANAGER_STATUS_INACTIVE,
      showCatalogResourceModal: false,
    };
  },
  apollo: {
    secretManagerStatus: {
      query: getSecretManagerStatusQuery,
      variables() {
        return {
          projectPath: this.fullPath,
        };
      },
      update({ projectSecretsManager }) {
        const newStatus = projectSecretsManager?.status || SECRET_MANAGER_STATUS_INACTIVE;

        if (newStatus !== SECRET_MANAGER_STATUS_PROVISIONING) {
          this.$apollo.queries.secretManagerStatus.stopPolling();
        }

        if (
          this.action === ACTION_ENABLE_SECRET_MANAGER &&
          newStatus === SECRET_MANAGER_STATUS_ACTIVE
        ) {
          this.$toast.show(s__('Secrets|Secrets Manager has been provisioned for this project.'));
        }

        return newStatus;
      },
      error() {
        this.$apollo.queries.secretManagerStatus.stopPolling(POLL_INTERVAL);
        this.hasError = true;

        if (this.action === ACTION_ENABLE_SECRET_MANAGER) {
          this.secretManagerStatus = SECRET_MANAGER_STATUS_INACTIVE;
        }
      },
      pollInterval: POLL_INTERVAL,
    },
  },
  computed: {
    isActive() {
      return this.secretManagerStatus === SECRET_MANAGER_STATUS_ACTIVE;
    },
    isLoading() {
      return this.$apollo.queries.secretManagerStatus.loading;
    },
    isProvisioning() {
      return this.secretManagerStatus === SECRET_MANAGER_STATUS_PROVISIONING;
    },
  },
  methods: {
    async enableProjectSecretsManager() {
      this.hasError = false;
      try {
        const {
          data: {
            projectSecretsManagerInitialize: { errors, projectSecretsManager },
          },
        } = await this.$apollo.mutate({
          mutation: enableSecretManagerMutation,
          variables: {
            projectPath: this.fullPath,
          },
        });

        if (errors.length) {
          throw new Error(errors[0]);
        }

        this.secretManagerStatus = projectSecretsManager.status;
        this.$apollo.queries.secretManagerStatus.startPolling(POLL_INTERVAL);
      } catch (error) {
        this.hasError = true;
      }
    },
    onToggleSecretManager() {
      if (this.isActive) {
        // TODO: disable secrets manager
      } else {
        this.action = ACTION_ENABLE_SECRET_MANAGER;
        this.enableProjectSecretsManager();
      }
    },
  },
};
</script>

<template>
  <div data-testid="secret-manager">
    <label class="gl-mb-1 gl-mr-3">
      {{ s__('Secrets|Secrets Manager') }}
    </label>
    <p class="gl-mb-2">
      {{
        s__(
          'Secrets|Enable the Secrets Manager to securely store and mange sensitive information for this project.',
        )
      }}
    </p>
    <gl-toggle
      :value="isActive"
      :label="s__('Secrets|Secrets Manager')"
      :disabled="isLoading || isProvisioning || isActive"
      :is-loading="isLoading || isProvisioning"
      label-position="hidden"
      name="secret_manager_enabled"
      data-testid="secret-manager-toggle"
      @change="onToggleSecretManager"
    />
    <p v-if="hasError" class="gl-mt-2 gl-text-red-500">
      {{ __('Something went wrong. Please try again.') }}
    </p>
  </div>
</template>
