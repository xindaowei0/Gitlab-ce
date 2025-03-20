<script>
import { GlModal } from '@gitlab/ui';
import { __, n__, s__ } from '~/locale';

export default {
  name: 'ApproveUsersModal',
  components: {
    GlModal,
  },
  expose: ['show', 'hide'],
  inject: ['beforeSubmitHook', 'beforeSubmitHookContexts', 'pendingUserCount'],
  props: {
    id: {
      type: String,
      requited: true,
    },
  },
  methods: {
    show() {
      this.$refs[this.id].show();
    },
    hide() {
      this.$refs[this.id].hide();
    },
    verifyApproveUsers() {
      const context = this.beforeSubmitHookContexts[this.id];
      const action = context.shouldPreventSubmit() && 'show';
      action && this[action]();
      return context.shouldPreventSubmit();
    },
  },
  mounted() {
    this.beforeSubmitHook(this.verifyApproveUsers);
  },
  computed: {
    text() {
      return n__(
        'ApplicationSettings|By changing this setting, you can also automatically approve %d user who is pending approval.',
        'ApplicationSettings|By changing this setting, you can also automatically approve %d users who are pending approval.',
        this.pendingUserCount,
      );
    },
    actionPrimary() {
      return {
        text: n__(
          'ApplicationSettings|Proceed and approve %d user',
          'ApplicationSettings|Proceed and approve %d users',
          this.pendingUserCount,
        ),
        attributes: {
          variant: 'confirm',
        },
      };
    },
    actionSecondary() {
      return {
        text: s__('ApplicationSettings|Proceed without auto-approval'),
        attributes: {
          category: 'secondary',
          variant: 'confirm',
        },
      };
    },
    actionCancel() {
      return {
        text: __('Cancel'),
      };
    },
  },
};
</script>

<template>
  <gl-modal
    :ref="id"
    :modal-id="id"
    :action-cancel="actionCancel"
    :action-primary="actionPrimary"
    :action-secondary="actionSecondary"
    :title="s__('ApplicationSettings|Change setting and approve pending users?')"
    @hide="$emit('hide')"
    @primary="$emit('primary')"
    @secondary="$emit('secondary')"
    >{{ text }}</gl-modal
  >
</template>
