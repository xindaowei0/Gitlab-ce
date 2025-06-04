<script>
import { GlAvatar, GlIcon, GlLoadingIcon, GlTooltip, GlButton, GlSprintf } from '@gitlab/ui';
import { unionBy } from 'lodash';
import { sortNameAlphabetically } from '~/work_items/utils';
import WorkItemSidebarDropdownWidget from '~/work_items/components/shared/work_item_sidebar_dropdown_widget.vue';
import usersSearchQuery from '~/graphql_shared/queries/workspace_autocomplete_users.query.graphql';
import SidebarParticipant from '~/sidebar/components/assignees/sidebar_participant.vue';
import { s__, __ } from '~/locale';
import alertSetAssignees from '../../graphql/mutations/alert_set_assignees.mutation.graphql';
import { i18n } from '../../../../work_items/constants';

export default {
  i18n: {
    FETCH_USERS_ERROR: s__(
      'AlertManagement|There was an error while updating the assignees list. Please try again.',
    ),
    UPDATE_ALERT_ASSIGNEES_ERROR: s__(
      'AlertManagement|There was an error while updating the assignees of the alert. Please try again.',
    ),
    UPDATE_ALERT_ASSIGNEES_GRAPHQL_ERROR: s__(
      'AlertManagement|This assignee cannot be assigned to this alert.',
    ),
    ASSIGNEES_BLOCK: s__('AlertManagement|Alert assignees: %{assignees}'),
  },
  components: {
    GlAvatar,
    GlIcon,
    GlLoadingIcon,
    GlTooltip,
    GlButton,
    GlSprintf,
    WorkItemSidebarDropdownWidget,
    SidebarParticipant,
  },
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    alert: {
      type: Object,
      required: true,
    },
    isEditable: {
      type: Boolean,
      required: false,
      default: true,
    },
    sidebarCollapsed: {
      type: Boolean,
      required: false,
    },
  },
  data() {
    return {
      isUpdating: false,
      searchStarted: false,
      searchKey: '',
      users: [],
      localAssigneeIds: [],
      assigneeIdsToShowAtTopOfTheListbox: [],
    };
  },
  apollo: {
    users: {
      query() {
        return usersSearchQuery;
      },
      variables() {
        return {
          fullPath: this.projectPath,
          search: this.searchKey,
          isProject: !this.isGroup,
        };
      },
      skip() {
        return !this.searchStarted;
      },
      update(data) {
        return this.isGroup ? data.groupWorkspace?.users : data.workspace?.users;
      },
      result({ data }) {
        if (!data) {
          // when data is not available, skip the update
          return;
        }
        const users = this.isGroup ? data?.groupWorkspace?.users : data?.workspace?.users;
        this.localUsers = unionBy(this.localUsers, users, 'id');
      },
      error() {
        this.$emit('error', i18n.fetchError);
      },
    },
  },
  computed: {
    currentUser() {
      return gon?.current_username;
    },
    assignees() {
      return this.alert?.assignees?.nodes || [];
    },
    userName() {
      return this.assignees[0]?.username;
    },
    userFullName() {
      return this.assignees[0]?.name;
    },
    userImg() {
      return this.assignees[0]?.avatarUrl;
    },
    dropdownText() {
      return __('Assignee');
    },
    selectedAssigneeId() {
      return this.localAssigneeIds[0];
    },
    isLoadingUsers() {
      return this.$apollo.queries.users.loading;
    },
    searchUsers() {
      // when there is no search text, then we show selected users first
      // followed by all other users
      if (this.searchKey === '') {
        const alphabetizedUsers = [...this.users].sort(sortNameAlphabetically);

        if (alphabetizedUsers.length === 0) {
          return [];
        }

        const currentUser = alphabetizedUsers.find(({ username }) => username === this.currentUser);

        const allUsers = unionBy([currentUser], alphabetizedUsers, 'id').map((user) => ({
          ...user,
          value: user?.id,
          text: user?.name,
        }));

        const selectedUsers = allUsers.filter(({ id }) =>
          this.assigneeIdsToShowAtTopOfTheListbox.includes(id),
        );

        const unselectedUsers = allUsers.filter(
          ({ id }) => !this.assigneeIdsToShowAtTopOfTheListbox.includes(id),
        );

        // don't show the selected section if it's empty
        if (selectedUsers.length === 0) {
          return allUsers.map((user) => ({
            ...user,
            value: user?.id,
            text: user?.name,
          }));
        }

        return [
          { options: selectedUsers, text: __('Selected') },
          { options: unselectedUsers, text: __('All users'), textSrOnly: true },
        ];
      }

      return [...this.users].map((user) => ({
        ...user,
        value: user?.id,
        text: user?.name,
      }));
    },
  },
  watch: {
    assignees: {
      handler(newVal) {
        this.localAssigneeIds = newVal.map(({ id }) => id);
        this.assigneeIdsToShowAtTopOfTheListbox = this.localAssigneeIds;
      },
      deep: true,
      immediate: true,
    },
    searchKey(newVal, oldVal) {
      if (newVal === '' && oldVal !== '') {
        this.assigneeIdsToShowAtTopOfTheListbox = this.localAssigneeIds;
      }
    },
  },
  methods: {
    getUsernameById(userId) {
      const user =
        this.users.find((u) => u.id === userId) || this.assignees.find((u) => u.id === userId);
      return user?.username;
    },

    updateAssignees(usernames) {
      this.isUpdating = true;

      this.$apollo
        .mutate({
          mutation: alertSetAssignees,
          variables: {
            iid: this.alert.iid,
            assigneeUsernames: usernames,
            fullPath: this.projectPath,
          },
        })
        .then(({ data: { issuableSetAssignees: { errors } = {} } = {} }) => {
          if (errors?.[0]) {
            this.$emit(
              'alert-error',
              `${this.$options.i18n.UPDATE_ALERT_ASSIGNEES_GRAPHQL_ERROR} ${errors[0]}`,
            );
          }
        })
        .catch(() => {
          this.$emit('alert-error', this.$options.i18n.UPDATE_ALERT_ASSIGNEES_ERROR);
        })
        .finally(() => {
          this.isUpdating = false;
        });
    },

    updateAlertAssignees(assigneeIds) {
      // Save the current assignees in case we need to revert
      const previousAssigneeIds = [...this.localAssigneeIds];

      // Optimistically update the UI
      this.localAssigneeIds = Array.isArray(assigneeIds) ? assigneeIds : [assigneeIds];
      // Convert IDs to usernames
      const assigneeUsernames = Array.isArray(assigneeIds)
        ? assigneeIds.map((id) => this.getUsernameById(id)).filter(Boolean)
        : [this.getUsernameById(assigneeIds)].filter(Boolean);

      // Handle unassign case
      const usernamesToSend = this.isActive(assigneeUsernames[0]) ? [''] : assigneeUsernames;

      this.isUpdating = true;

      this.$apollo
        .mutate({
          mutation: alertSetAssignees,
          variables: {
            iid: this.alert.iid,
            assigneeUsernames: usernamesToSend,
            fullPath: this.projectPath,
          },
        })
        .then(({ data: { issuableSetAssignees: { errors } = {} } = {} }) => {
          if (errors?.[0]) {
            // Revert to previous state if there was an error
            this.localAssigneeIds = previousAssigneeIds;
            this.assigneeIdsToShowAtTopOfTheListbox = previousAssigneeIds;
            this.$emit(
              'alert-error',
              `${this.$options.i18n.UPDATE_ALERT_ASSIGNEES_GRAPHQL_ERROR} ${errors[0]}`,
            );
          }
        })
        .catch(() => {
          // Revert to previous state if there was an error
          this.localAssigneeIds = previousAssigneeIds;
          this.assigneeIdsToShowAtTopOfTheListbox = previousAssigneeIds;
          this.$emit('alert-error', this.$options.i18n.UPDATE_ALERT_ASSIGNEES_ERROR);
        })
        .finally(() => {
          this.isUpdating = false;
        });
    },

    handleAssignYourself(assigneeUsername) {
      const usernamesToSend = [assigneeUsername];

      this.updateAssignees(usernamesToSend);
    },

    // Modified isActive to work with both usernames and IDs
    isActive(identifier) {
      return this.assignees.nodes?.some?.(
        (assignee) => assignee.username === identifier || assignee.id === identifier,
      );
    },
    setLocalAssigneeIdsOnEvent(assignees) {
      const singleSelectAssignee = assignees === null ? [] : [assignees];
      this.localAssigneeIds = singleSelectAssignee;
    },
    handleAssigneeClick(assignees) {
      this.setLocalAssigneeIdsOnEvent(assignees);
    },
    setSearchKey(value) {
      this.searchKey = value;
      this.searchStarted = true;
    },
    onDropdownShown() {
      this.searchStarted = true;
    },
    onDropdownHide() {
      this.setSearchKey('');
      this.assigneeIdsToShowAtTopOfTheListbox = this.localAssigneeIds;
    },
  },
};
</script>

<template>
  <div
    class="alert-assignees gl-w-7/10 gl-py-5"
    :class="{ 'gl-border-b-1 gl-border-b-default gl-border-b-solid': !sidebarCollapsed }"
  >
    <template v-if="sidebarCollapsed">
      <div
        ref="assignees"
        class="gl-mb-6 gl-ml-6"
        data-testid="assignees-icon"
        @click="$emit('toggle-sidebar')"
      >
        <gl-icon name="user" />
        <gl-loading-icon v-if="isUpdating" size="sm" />
      </div>
      <gl-tooltip :target="() => $refs.assignees" boundary="viewport" placement="left">
        <gl-sprintf :message="$options.i18n.ASSIGNEES_BLOCK">
          <template #assignees>
            {{ userName }}
          </template>
        </gl-sprintf>
      </gl-tooltip>
    </template>

    <template v-else>
      <work-item-sidebar-dropdown-widget
        :multi-select="false"
        :dropdown-label="dropdownText"
        :loading="isLoadingUsers"
        :can-update="isEditable"
        dropdown-name="assignee"
        :header-text="__('Select assignee')"
        :list-items="searchUsers"
        :item-value="selectedAssigneeId"
        :update-in-progress="isUpdating"
        :reset-button-label="__('Unassign')"
        clear-search-on-item-select
        @dropdownShown="onDropdownShown"
        @updateValue="updateAlertAssignees"
        @updateSelected="handleAssigneeClick"
        @searchStarted="setSearchKey"
        @dropdownHidden="onDropdownHide"
      >
        <template #loading>
          <gl-loading-icon size="sm" class="gl-absolute gl-right-3 gl-top-2" />
        </template>
        <template #list-item="{ item }">
          <sidebar-participant :user="item" />
        </template>

        <template #none>
          <div class="gl-flex gl-items-center gl-gap-2 gl-text-subtle">
            <span>{{ __('None') }}</span>
            <template v-if="currentUser && isEditable">
              <span>-</span>
              <gl-button
                class="!gl-text-inherit hover:!gl-text-link"
                variant="link"
                data-testid="assign-self"
                @click.stop="handleAssignYourself(currentUser)"
              >
                {{ __('assign yourself') }}
              </gl-button>
            </template>
          </div>
        </template>

        <template #readonly>
          <div v-if="userName" class="gl-mt-2 gl-inline-flex" data-testid="assigned-users">
            <span class="gl-relative gl-mr-4">
              <gl-avatar :src="userImg" :size="32" :alt="userName" />
            </span>
            <span class="gl-flex gl-flex-col gl-overflow-hidden">
              <strong class="dropdown-menu-user-full-name">
                {{ userFullName }}
              </strong>
              <span class="dropdown-menu-user-username">@{{ userName }}</span>
            </span>
          </div>
          <span v-else class="gl-flex gl-items-center gl-leading-normal">
            {{ __('None') }}
          </span>
        </template>
      </work-item-sidebar-dropdown-widget>
    </template>
  </div>
</template>

<style scoped>
::v-deep .gl-new-dropdown-panel {
  left: 10px !important;
}
</style>
