<script>
import { GlButton, GlModal } from '@gitlab/ui';
import { BV_HIDE_MODAL, BV_SHOW_MODAL } from '~/lib/utils/constants';
import { visitUrl } from '~/lib/utils/url_utility';
import { I18N_NEW_WORK_ITEM_BUTTON_LABEL, sprintfWorkItem } from '../constants';
import CreateWorkItem from './create_work_item.vue';

export default {
  components: {
    CreateWorkItem,
    GlButton,
    GlModal,
  },
  props: {
    workItemType: {
      type: String,
      required: false,
      default: null,
    },
  },
  computed: {
    modalId() {
      return 'create-work-item-modal';
    },
    newWorkItemText() {
      return sprintfWorkItem(I18N_NEW_WORK_ITEM_BUTTON_LABEL, this.workItemType);
    },
  },
  methods: {
    hideModal() {
      this.$root.$emit(BV_HIDE_MODAL, this.modalId);
    },
    showModal() {
      this.$root.$emit(BV_SHOW_MODAL, this.modalId);
    },
    handleCreation(workItem) {
      visitUrl(workItem.webUrl);
    },
  },
};
</script>

<template>
  <div>
    <gl-button
      category="primary"
      variant="confirm"
      data-testid="new-epic-button"
      @click="showModal"
      >{{ newWorkItemText }}</gl-button
    >
    <gl-modal :modal-id="modalId" hide-footer no-focus-on-show>
      <create-work-item
        :work-item-type="workItemType"
        :modal-id="modalId"
        @cancel="hideModal"
        @workItemCreated="handleCreation"
      />
    </gl-modal>
  </div>
</template>
