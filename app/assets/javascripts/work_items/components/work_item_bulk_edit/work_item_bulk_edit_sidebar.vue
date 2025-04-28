<script>
import { GlForm } from '@gitlab/ui';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import axios from '~/lib/utils/axios_utils';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import WorkItemBulkEditLabels from './work_item_bulk_edit_labels.vue';
import WorkItemBulkEditState from './work_item_bulk_edit_state.vue';

export default {
  components: {
    GlForm,
    WorkItemBulkEditLabels,
    WorkItemBulkEditState,
  },
  props: {
    checkedItems: {
      type: Array,
      required: false,
      default: () => [],
    },
    fullPath: {
      type: String,
      required: true,
    },
    isEpicsList: {
      type: Boolean,
      required: false,
      default: false,
    },
    isGroup: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      addLabelIds: [],
      removeLabelIds: [],
      state: undefined,
    };
  },
  computed: {
    bulkEditEndpoint() {
      const domain = gon.relative_url_root || '';
      const basePath = this.isGroup ? `groups/${this.fullPath}` : this.fullPath;
      return `${domain}/${basePath}/-/issues/bulk_update`;
    },
  },
  methods: {
    handleFormSubmitted() {
      if (this.isEpicsList) {
        this.performBulkEdit();
      } else {
        this.performLegacyBulkEdit();
      }
    },
    performBulkEdit() {
      this.$emit('bulk-edit', {
        ids: this.checkedItems.map((item) => item.id),
        addLabelIds: this.addLabelIds,
        removeLabelIds: this.removeLabelIds,
      });
      this.addLabelIds = [];
      this.removeLabelIds = [];
    },
    performLegacyBulkEdit() {
      const update = {
        add_label_ids: this.addLabelIds.map(getIdFromGraphQLId),
        issuable_ids: this.checkedItems.map((item) => getIdFromGraphQLId(item.id)).join(','),
        remove_label_ids: this.removeLabelIds.map(getIdFromGraphQLId),
        state_event: this.state,
      };

      axios
        .post(this.bulkEditEndpoint, { update })
        .then(() => {
          window.location.reload();
        })
        .catch((error) => {
          Sentry.captureException(error);
        });
    },
  },
};
</script>

<template>
  <gl-form id="work-item-list-bulk-edit" class="gl-p-5" @submit.prevent="handleFormSubmitted">
    <work-item-bulk-edit-state v-if="!isEpicsList" @select="state = $event" />
    <work-item-bulk-edit-labels
      :form-label="__('Add labels')"
      :full-path="fullPath"
      :is-group="isGroup"
      :selected-labels-ids="addLabelIds"
      @select="addLabelIds = $event"
    />
    <work-item-bulk-edit-labels
      :checked-items="checkedItems"
      :form-label="__('Remove labels')"
      :full-path="fullPath"
      :is-group="isGroup"
      :selected-labels-ids="removeLabelIds"
      @select="removeLabelIds = $event"
    />
  </gl-form>
</template>
