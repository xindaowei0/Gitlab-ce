<script>
import axios from '~/lib/utils/axios_utils';
import { roleDropdownItems } from '~/members/utils';
import {
  GROUP_LINK_ACCESS_LEVEL_PROPERTY_NAME,
  MEMBERS_TAB_TYPES,
  MEMBER_ACCESS_LEVEL_PROPERTY_NAME,
  I18N_ROLE_SAVE_ERROR,
  I18N_ROLE_SAVE_SUCCESS,
} from '~/members/constants';
import * as Sentry from '~/ci/runner/sentry_utils';
import RoleDetailsDrawer from './role_details_drawer.vue';

// The API to update members uses different property names for the access level, depending on if it's a user or a group.
// Users use 'access_level', groups use 'group_access'.
const ACCESS_LEVEL_PROPERTY_NAME = {
  [MEMBERS_TAB_TYPES.user]: MEMBER_ACCESS_LEVEL_PROPERTY_NAME,
  [MEMBERS_TAB_TYPES.group]: GROUP_LINK_ACCESS_LEVEL_PROPERTY_NAME,
};

export default {
  components: { RoleDetailsDrawer },
  inject: ['namespace'],
  props: {
    member: {
      type: Object,
      required: false,
      default: null,
    },
    memberPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      selectedRole: {},
      isSavingRole: false,
      alert: null,
    };
  },
  computed: {
    roles() {
      return roleDropdownItems(this.member);
    },
    initialRole() {
      return this.roles.flatten.find(
        ({ accessLevel }) => accessLevel === this.member.accessLevel.integerValue,
      );
    },
  },
  watch: {
    member: {
      immediate: true,
      handler() {
        // Clear any alerts if the selected member was changed.
        this.alert = null;
        if (this.member) {
          this.selectedRole = this.initialRole;
        }
      },
    },
    isSavingRole() {
      this.$emit('update:busy', this.isSavingRole);
    },
  },
  methods: {
    async saveRole() {
      try {
        this.isSavingRole = true;
        this.alert = null;
        await this.callRoleUpdateApi();

        this.updateMemberRole();
        this.alert = { message: I18N_ROLE_SAVE_SUCCESS, variant: 'success' };
      } catch (error) {
        Sentry.captureException(error);
        this.alert = { message: I18N_ROLE_SAVE_ERROR, variant: 'danger', dismissible: false };
      } finally {
        this.isSavingRole = false;
      }
    },
    async callRoleUpdateApi() {
      const url = this.memberPath.replace(':id', this.member.id);
      const accessLevelProp = ACCESS_LEVEL_PROPERTY_NAME[this.namespace];

      return axios.put(url, {
        [accessLevelProp]: this.selectedRole.accessLevel,
        member_role_id: this.selectedRole.memberRoleId,
      });
    },
    updateMemberRole() {
      const { member, selectedRole } = this;
      // Update the access level on the member object so that the members table shows the new role.
      member.accessLevel = {
        stringValue: selectedRole.text,
        integerValue: selectedRole.accessLevel,
        description: selectedRole.description,
        memberRoleId: selectedRole.memberRoleId,
      };
    },
    setRole(role) {
      this.selectedRole = role;
      // Reset the alert and saving state.
      this.alert = null;
      this.isSavingRole = false;
    },
    closeDrawer() {
      this.$emit('close');
      this.alert = null;
    },
  },
};
</script>

<template>
  <role-details-drawer
    v-if="member"
    :member="member"
    :role="selectedRole"
    :roles="roles"
    :initial-role="initialRole"
    :busy="isSavingRole"
    :alert.sync="alert"
    @save="saveRole"
    @cancel="setRole(initialRole)"
    @close="closeDrawer"
    @change="setRole"
  />
</template>
