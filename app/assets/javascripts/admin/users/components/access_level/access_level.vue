<script>
import { GlFormRadioGroup, GlFormRadio } from '@gitlab/ui';
import { s__ } from '~/locale';

export const USER_TYPES = {
  regular: { value: 'regular', text: s__('AdminUsers|Regular') },
  auditor: { value: 'auditor', text: s__('AdminUsers|Auditor') },
  admin: { value: 'admin', text: s__('AdminUsers|Administrator') },
};

export default {
  components: { GlFormRadioGroup, GlFormRadio },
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
  <gl-form-radio-group v-model="currentAccessLevel" name="user[access_level]" class="gl-mb-5">
    <label class="gl-mb-2">{{ s__('AdminUsers|User type') }}</label>
    <p class="gl-text-subtle">
      {{ s__('AdminUsers|Define user access to groups, projects, resources, and the Admin area.') }}
    </p>

    <gl-form-radio
      :value="$options.USER_TYPES.regular.value"
      :disabled="isCurrentUser"
      class="gl-mb-3"
    >
      {{ $options.USER_TYPES.regular.text }}
      <template #help>{{ s__('AdminUsers|Access to their groups and projects.') }}</template>
    </gl-form-radio>
    <gl-form-radio
      v-if="licenseAllowsAuditorUser"
      :value="$options.USER_TYPES.auditor.value"
      :disabled="isCurrentUser"
      class="gl-mb-3"
    >
      {{ $options.USER_TYPES.admin.text }}
      <template #help>{{
        s__('AdminUsers|Read-only access to all groups and projects. No access to the Admin area.')
      }}</template>
    </gl-form-radio>
    <gl-form-radio :value="$options.USER_TYPES.admin.value" :disabled="isCurrentUser">
      {{ $options.USER_TYPES.admin.text }}
      <template #help>{{ adminHelpText }}</template>
    </gl-form-radio>
  </gl-form-radio-group>
</template>
