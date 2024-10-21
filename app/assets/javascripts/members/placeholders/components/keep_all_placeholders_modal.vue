<script>
import { GlModal } from '@gitlab/ui';
import { __ } from '~/locale';
import keepAllAsPlaceholdersMutation from '../graphql/mutations/keep_all_as_placeholders.mutation.graphql';

export default {
  components: {
    GlModal,
  },
  props: {
    modalId: {
      type: String,
      required: true,
    },
  },
  methods: {
    keepAllAsPlaceholders() {
      this.$apollo
        .mutate({
          mutation: keepAllAsPlaceholdersMutation,
          variables: {},
        })
        .then(() => {})
        .catch(() => {});
    },
  },
  primaryAction: {
    text: __('Confirm'),
  },
  cancelAction: {
    text: __('Cancel'),
  },
};
</script>

<template>
  <gl-modal
    cancel-variant="light"
    size="md"
    :ok-title="s__('UserMapping|Confirm')"
    :modal-id="modalId"
    :title="s__('UserMapping|Keep all as placeholders?')"
    :action-primary="$options.primaryAction"
    :action-cancel="$options.cancelAction"
    @primary="keepAllAsPlaceholders"
  >
    {{
      s__(
        'UserMapping|If you keep all remaining placeholders, you cannot reassign their contributions to users in the future. Ensure all required reassignments are completed before choosing to keep remaining placeholders.',
      )
    }}
  </gl-modal>
</template>
