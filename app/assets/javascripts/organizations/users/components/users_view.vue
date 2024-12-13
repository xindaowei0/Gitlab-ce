<script>
import { GlButton, GlKeysetPagination, GlLoadingIcon } from '@gitlab/ui';
import UsersTable from '~/vue_shared/components/users_table/users_table.vue';
import {
  FIELD_CREATED_AT,
  FIELD_LAST_ACTIVITY_ON,
  FIELD_NAME,
  FIELD_ORGANIZATION_ROLE,
} from '~/vue_shared/components/users_table/constants';
import UserDetailsDrawer from '~/organizations/users/components/user_details_drawer.vue';
import { ACCESS_LEVEL_LABEL } from '~/organizations/shared/constants';

export default {
  name: 'UsersView',
  components: {
    UserDetailsDrawer,
    GlButton,
    GlLoadingIcon,
    GlKeysetPagination,
    UsersTable,
  },
  inject: ['paths'],
  usersTable: {
    fieldsToRender: [FIELD_NAME, FIELD_ORGANIZATION_ROLE, FIELD_CREATED_AT, FIELD_LAST_ACTIVITY_ON],
    columnWidths: {
      [FIELD_ORGANIZATION_ROLE]: 'gl-w-20',
    },
  },
  props: {
    users: {
      type: Array,
      required: false,
      default: () => [],
    },
    pageInfo: {
      type: Object,
      required: true,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      userDetailsDrawerActiveUser: null,
      isUserDetailsDrawerBusy: false,
    };
  },
  methods: {
    setUserDetailsDrawerActiveUser(user) {
      this.userDetailsDrawerActiveUser = user;
    },
    setIsUserDetailsDrawerBusy(isBusy) {
      this.isUserDetailsDrawerBusy = isBusy;
    },
    accessLevelText(accessLevel) {
      return ACCESS_LEVEL_LABEL[accessLevel.stringValue];
    },
    emitRoleChange() {
      this.$emit('role-change');
    },
  },
};
</script>

<template>
  <div>
    <gl-loading-icon v-if="loading" class="gl-mt-5" size="md" />
    <template v-else>
      <users-table
        :users="users"
        :admin-user-path="paths.adminUser"
        :fields-to-render="$options.usersTable.fieldsToRender"
        :column-widths="$options.usersTable.columnWidths"
      >
        <template #organization-role="{ user }">
          <gl-button
            class="gl-block"
            variant="link"
            :disabled="isUserDetailsDrawerBusy"
            @click="setUserDetailsDrawerActiveUser(user)"
          >
            {{ accessLevelText(user.accessLevel) }}
          </gl-button>
        </template>
      </users-table>
      <div class="gl-flex gl-justify-center">
        <gl-keyset-pagination v-bind="pageInfo" @prev="$emit('prev')" @next="$emit('next')" />
      </div>
    </template>
    <user-details-drawer
      :user="userDetailsDrawerActiveUser"
      @busy="setIsUserDetailsDrawerBusy($event)"
      @close="setUserDetailsDrawerActiveUser(null)"
      @role-change="emitRoleChange"
    />
  </div>
</template>
