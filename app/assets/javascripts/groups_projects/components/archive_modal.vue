<script>
import { GlModal } from '@gitlab/ui';
import { sprintf } from '@gitlab/ui/dist/utils/i18n';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import { archiveProject } from '~/api/projects_api';
import { archiveGroup } from '~/api/groups_api';
import { RESOURCE_TYPES } from '~/groups_projects/constants';

export default {
  name: 'ArchiveModal',
  components: {
    GlModal,
  },
  model: {
    prop: 'visible',
    event: 'change',
  },
  props: {
    visible: {
      type: Boolean,
      required: false,
      default: false,
    },
    modalId: {
      type: String,
      required: true,
    },
    resourceType: {
      type: String,
      required: true,
      validator: (value) => RESOURCE_TYPES.includes(value),
    },
    resourceId: {
      type: String,
      required: true,
    },
  },
  modal: {
    actionPrimary: { text: __('Yes') },
    actionCancel: { text: __('Cancel') },
  },
  computed: {
    title() {
      return sprintf(__('Archive %{resourceType}'), { resourceType: this.resourceType });
    },
    body() {
      return sprintf(__('Are you sure you want to archive this %{resourceType}'), {
        resourceType: this.resourceType,
      });
    },
    archiveResource() {
      return this.resourceType === 'group' ? archiveGroup : archiveProject;
    },
  },
  methods: {
    async handlePrimary() {
      try {
        await this.archiveResource(this.resourceId);
        this.$emit('success');
      } catch (error) {
        createAlert({
          message: sprintf(
            __(
              'An error occurred while archiving the %{resourceType}. Please refresh the page an try again.',
            ),
            { resourceType: this.resourceType },
          ),
          error,
          captureError: true,
        });
      }
    },
  },
};
</script>

<template>
  <gl-modal
    v-bind="$options.modal"
    size="sm"
    :modal-id="modalId"
    :visible="visible"
    :title="title"
    @primary.prevent="handlePrimary"
    @change="$emit('change')"
  >
    {{ body }}
  </gl-modal>
</template>
