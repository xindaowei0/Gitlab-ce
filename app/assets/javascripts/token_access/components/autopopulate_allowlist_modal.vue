<script>
import { GlModal, GlSprintf } from '@gitlab/ui';
import { __, s__ } from '~/locale';

export default {
  name: 'AutopopulateAllowlistModal',
  components: {
    GlModal,
    GlSprintf,
  },
  inject: ['projectName'],
  props: {
    showAutopopulateModal: {
      type: Boolean,
      required: true,
    },
  },
  apollo: {},
  data() {
    return {};
  },
  computed: {},
  methods: {
    autopopulateAllowlist() {
      // TODO: GraphQL for autopopulating
      this.$toast.show(
        s__('CICD|Authentication log entries were successfully added to the allowlist.'),
      );
      this.hideModal();
    },
    hideModal() {
      this.$emit('hide');
    },
  },
  modal: {
    actionPrimary: {
      text: __('Add entries'),
      attributes: {
        variant: 'confirm',
      },
    },
    actionSecondary: {
      text: __('Cancel'),
      attributes: {
        variant: 'default',
      },
    },
  },
};
</script>

<template>
  <gl-modal
    :visible="showAutopopulateModal"
    :title="s__('CICD|Add all authentication log entries to the allowlist')"
    :action-primary="$options.modal.actionPrimary"
    :action-secondary="$options.modal.actionSecondary"
    modal-id="autopopulate-allowlist-modal"
    @primary="autopopulateAllowlist"
    @secondary="hideModal"
  >
    <!-- TODO: Add error handling -->
    <p>
      <gl-sprintf
        :message="
          s__(
            `CICD|You're about to add all entries from the authentication log to the allowlist for %{projectName}. Duplicate entries will be ignored.`,
          )
        "
      >
        <template #projectName>
          <b>{{ projectName }}</b>
        </template>
      </gl-sprintf>
    </p>
    <p>
      {{
        s__(
          'CICD|Groups and projects on the allowlist are authorized to use a CI/CD job token to authenticate requests to this project. Entries added from the authentication log can be removed later if needed.',
        )
      }}
    </p>
    <p>
      {{
        s__(
          'CICD|The process to add entries could take a moment to complete with large logs or allowlists.',
        )
      }}
    </p>
  </gl-modal>
</template>
