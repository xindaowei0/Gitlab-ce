<script>
import DangerConfirmModal from '~/vue_shared/components/confirm_danger/confirm_danger_modal.vue';
import { renderLeaveSuccessToast } from '~/vue_shared/components/groups_list/utils';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import { deleteGroupMember } from '~/api/groups_api';

export default {
  name: 'GroupListItemLeaveModal',
  components: {
    DangerConfirmModal,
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
    group: {
      type: Object,
      required: true,
    },
  },
  i18n: {
    leaveErrorMessage: __(
      'An error occurred while leaving the group. Please refresh the page to try again.',
    ),
  },
  data() {
    return {
      isLeaveModalLoading: false,
    };
  },
  methods: {
    async onLeaveModalConfirm() {
      this.isLeaveModalLoading = true;

      try {
        await deleteGroupMember(this.group.id, gon.current_user_id);
        this.$emit('confirm');
        renderLeaveSuccessToast(this.group);
      } catch (error) {
        createAlert({ message: this.$options.i18n.leaveErrorMessage, error, captureError: true });
      } finally {
        this.isLeaveModalLoading = false;
      }
    },
  },
};
</script>

<template>
  <danger-confirm-modal
    :visible="visible"
    :modal-id="modalId"
    :phrase="group.fullName"
    :confirm-loading="isLeaveModalLoading"
    @confirm.prevent="onLeaveModalConfirm"
    @change="$emit('change', $event)"
  />
</template>
