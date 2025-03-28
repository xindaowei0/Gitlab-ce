<script>
import { GlFormRadioGroup, GlFormRadio, GlCard } from '@gitlab/ui';
import { s__ } from '~/locale';
import AdminRoleDropdown from './admin_role_dropdown.vue';

export const USER_TYPES = {
  regular: s__('AdminUsers|Regular'),
  auditor: s__('AdminUsers|Auditor'),
  admin: s__('AdminUsers|Administrator'),
};

export default {
  components: { GlFormRadioGroup, GlFormRadio, GlCard, AdminRoleDropdown },
  props: {
    accessLevel: {
      type: String,
      required: true,
    },
    isCurrentUser: {
      type: Boolean,
      required: true,
    },
    licenseAllowsAuditorUser: {
      type: Boolean,
      required: true,
    },
    adminRoleId: {
      type: Number,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      currentAccessLevel: this.accessLevel,
    };
  },
  computed: {
    adminHelpText() {
      return this.isCurrentUser
        ? s__(
            'AdminUsers|Full access to all groups, projects, users, features, and the Admin area. You cannot remove your own administrator access.',
          )
        : s__(
            'AdminUsers|Full access to all groups, projects, users, features, and the Admin area.',
          );
    },
  },
  USER_TYPES,
};
</script>

<template>
  <div>
    <gl-form-radio-group v-model="currentAccessLevel" name="user[access_level]" class="gl-mb-5">
      <label class="gl-mb-2">{{ s__('AdminUsers|User type') }}</label>
      <p class="gl-text-subtle">
        {{
          s__('AdminUsers|Define user access to groups, projects, resources, and the Admin area.')
        }}
      </p>

      <gl-form-radio value="regular" :disabled="isCurrentUser" class="gl-mb-3">
        {{ s__('AdminUsers|Regular') }}
        <template #help>{{ s__('AdminUsers|Access to their groups and projects.') }}</template>
      </gl-form-radio>
      <gl-form-radio
        v-if="licenseAllowsAuditorUser"
        value="auditor"
        :disabled="isCurrentUser"
        class="gl-mb-3"
      >
        {{ s__('AdminUsers|Auditor') }}
        <template #help>{{
          s__(
            'AdminUsers|Read-only access to all groups and projects. No access to the Admin area unless assigned a custom admin role.',
          )
        }}</template>
      </gl-form-radio>
      <gl-form-radio value="admin" :disabled="isCurrentUser">
        {{ s__('AdminUsers|Administrator') }}
        <template #help>{{ adminHelpText }}</template>
      </gl-form-radio>
    </gl-form-radio-group>

    <gl-card class="gl-mb-7 gl-bg-transparent">
      <admin-role-dropdown :role-id="adminRoleId" />
    </gl-card>
  </div>
</template>
