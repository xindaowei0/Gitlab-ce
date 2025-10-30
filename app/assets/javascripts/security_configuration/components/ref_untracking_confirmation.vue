<script>
import { GlModal, GlFormCheckbox, GlBadge } from '@gitlab/ui';
import { __, sprintf } from '~/locale';

export default {
  components: {
    GlModal,
    GlFormCheckbox,
    GlBadge,
  },
  props: {
    refToUntrack: {
      type: Object,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      archiveVulnerabilities: true,
    };
  },
  computed: {
    modalTitle() {
      if (!this.refToUntrack) return '';

      const refType = this.refToUntrack.refType === 'TAG' ? __('tag') : __('branch');
      return sprintf(__('Remove tracking for %{refType}'), { refType });
    },
    confirmationMessage() {
      if (!this.refToUntrack) return '';

      return sprintf(__('Are you sure you want to remove tracking from this %{refType}?'), {
        refType: this.refToUntrack.refType === 'TAG' ? __('tag') : __('branch'),
      });
    },
    vulnerabilityCount() {
      return this.refToUntrack?.vulnerabilitiesCount || 0;
    },
    actionPrimaryProps() {
      return {
        text: __('Remove tracking'),
        attributes: {
          variant: 'danger',
        },
      };
    },
    actionCancelProps() {
      return {
        text: __('Cancel'),
      };
    },
  },
  watch: {
    refToUntrack() {
      // This ensures that the checkbox is always checked when the modal is opened
      this.archiveVulnerabilities = true;
    },
  },
  methods: {
    handlePrimary() {
      this.$emit('confirm', {
        refId: this.refToUntrack.id,
        archiveVulnerabilities: this.archiveVulnerabilities,
      });
    },
  },
};
</script>

<template>
  <gl-modal
    :visible="refToUntrack !== null"
    :title="modalTitle"
    :action-primary="actionPrimaryProps"
    :action-cancel="actionCancelProps"
    modal-id="untrack-ref-confirmation-modal"
    size="sm"
    @primary="handlePrimary"
    @hidden="$emit('cancel')"
  >
    <p>{{ confirmationMessage }}</p>
    <p>
      {{ __('If you do not archive associated vulnerabilities, the data for') }}
      <gl-badge variant="neutral" class="gl-mx-1">{{ vulnerabilityCount }}</gl-badge>
      {{
        n__(
          'vulnerability will be permanently deleted.',
          'vulnerabilities will be permanently deleted.',
          vulnerabilityCount,
        )
      }}
    </p>
    <gl-form-checkbox v-model="archiveVulnerabilities" data-testid="archive-checkbox">
      {{ __('Archive associated vulnerabilities') }}
    </gl-form-checkbox>
  </gl-modal>
</template>
