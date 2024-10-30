<script>
import ListActions from '~/vue_shared/components/list_actions/list_actions.vue';
import { ACTION_DELETE, ACTION_DELETE_WITH_CONTRIBUTIONS } from '~/organizations/users/constants';
import eventHub, {
  EVENT_OPEN_DELETE_USER_MODAL,
} from '~/admin/users/components/modals/delete_user_modal_event_hub';
import { s__ } from '~/locale';

export default {
  name: 'UserActions',
  components: { ListActions },
  i18n: {
    delete: {
      title: s__('AdminUsers|Delete User %{username}?'),
      primaryButtonLabel: s__('AdminUsers|Delete user'),
      messageBody:
        s__(`AdminUsers|You are about to permanently delete the user %{username}. This will delete all the
        issues, merge requests, groups, and projects linked to them. After you %{strongStart}Delete
        user%{strongEnd}, you cannot undo this action or recover the data.`),
    },
    deleteWithContributions: {
      title: s__('AdminUsers|Delete User %{username} and contributions?'),
      primaryButtonLabel: s__('AdminUsers|Delete user and contributions'),
      messageBody:
        s__(`AdminUsers|You are about to permanently delete the user %{username}. Issues, merge requests,
          and groups linked to them will be transferred to a system-wide "Ghost-user". After you
          %{strongStart}Delete user%{strongEnd}, you cannot undo this action or recover the data.`),
    },
  },
  props: {
    user: {
      type: Object,
      required: true,
    },
  },
  computed: {
    actions() {
      return {
        [ACTION_DELETE]: {
          text: s__('AdminUsers|Delete user'),
          action: () => {
            eventHub.$emit(EVENT_OPEN_DELETE_USER_MODAL, {
              username: this.user.username,
              userDeletionObstacles: [],
              i18n: this.$options.i18n.delete,
            });
          },
          extraAttrs: {
            class: '!gl-text-red-500',
          },
        },
        [ACTION_DELETE_WITH_CONTRIBUTIONS]: {
          text: s__('AdminUsers|Delete user and contributions'),
          action: () => {
            eventHub.$emit(EVENT_OPEN_DELETE_USER_MODAL, {
              username: this.user.username,
              userDeletionObstacles: [],
              i18n: this.$options.i18n.deleteWithContributions,
            });
          },
          extraAttrs: {
            class: '!gl-text-red-500',
          },
        },
      };
    },
    availableActions() {
      return this.user.userPermissions.deleteUser
        ? [ACTION_DELETE, ACTION_DELETE_WITH_CONTRIBUTIONS]
        : [];
    },
    hasAvailableActions() {
      return this.availableActions.length > 0;
    },
  },
};
</script>

<template>
  <list-actions
    v-if="hasAvailableActions"
    :actions="actions"
    :available-actions="availableActions"
  />
</template>
