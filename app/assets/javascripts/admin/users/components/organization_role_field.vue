<script>
import { GlFormGroup, GlCollapsibleListbox } from '@gitlab/ui';
import { ACCESS_LEVEL_GUEST_STRING, ACCESS_LEVEL_OWNER_STRING } from '~/access_level/constants';
import { __ } from '~/locale';

export default {
  name: 'OrganizationRoleField',
  i18n: {
    label: __('Role'),
  },
  inputName: 'user[organization_users_attributes][][access_level]',
  inputId: 'user_organization_access_level',
  roleListboxItems: [
    {
      text: __('User'),
      value: ACCESS_LEVEL_GUEST_STRING,
    },
    {
      text: __('Owner'),
      value: ACCESS_LEVEL_OWNER_STRING,
    },
  ].map(({ value, ...item }) => ({ value: value.toLowerCase(), ...item })),
  components: { GlFormGroup, GlCollapsibleListbox },
  data() {
    return {
      roleAccessLevel: ACCESS_LEVEL_GUEST_STRING.toLowerCase(),
    };
  },
};
</script>

<template>
  <gl-form-group :label="$options.i18n.label">
    <gl-collapsible-listbox
      v-model="roleAccessLevel"
      block
      toggle-class="gl-form-input-xl"
      :items="$options.roleListboxItems"
    />
    <input
      :id="$options.inputId"
      :name="$options.inputName"
      :value="roleAccessLevel"
      type="hidden"
    />
  </gl-form-group>
</template>
