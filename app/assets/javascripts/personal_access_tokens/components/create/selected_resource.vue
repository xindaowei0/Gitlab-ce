<script>
import { GlCollapsibleListbox, GlButton } from '@gitlab/ui';
import xor from 'lodash/xor';
import keyBy from 'lodash/keyBy';
import { s__ } from '~/locale';
import { ACTION_NAMES } from './constants';

export default {
  name: 'SelectedResource',
  components: { GlCollapsibleListbox, GlButton },
  props: {
    resource: {
      type: Object,
      required: true,
    },
    selectedPermissions: {
      type: Array,
      required: true,
    },
  },
  computed: {
    dropdownItems() {
      return this.resource.permissions.map((permission) => ({
        text: ACTION_NAMES[permission.action] || permission.action,
        value: permission.name,
      }));
    },
    resourceSelectedPermissions() {
      const set = new Set(this.selectedPermissions);
      return this.resource.permissions.filter((permission) => set.has(permission));
    },
    permissionLookup() {
      return keyBy(this.resource.permissions, (permission) => permission.name);
    },
    selectedPermissionKeys() {
      return this.resourceSelectedPermissions.map(({ name }) => name);
    },
    dropdownToggleText() {
      return this.resourceSelectedPermissions.length
        ? this.resourceSelectedPermissions
            .map(({ action }) => ACTION_NAMES[action] || action)
            .join(', ') // TODO: Is there a way to localize a comma-delimited list?
        : s__('AccessTokens|Select permission');
    },
  },
  methods: {
    emitChangedPermission(selectedPermissions) {
      // A listbox with the "multiple" attribute will emit a checked permissions array rather than
      // what was toggled. We need to figure out which permission was toggled and emit only that.
      const [value] = xor(selectedPermissions, this.selectedPermissionKeys);
      this.$emit('select', this.permissionLookup[value]);
    },
  },
};
</script>

<template>
  <li class="gl-flex gl-gap-3">
    <div>
      {{ resource.name }}
      <p class="gl-mb-0 gl-mt-2 gl-line-clamp-2 gl-text-sm gl-text-subtle">
        {{ resource.description }}
      </p>
    </div>

    <div class="gl-ml-auto gl-whitespace-nowrap">
      <gl-collapsible-listbox
        :items="dropdownItems"
        :selected="selectedPermissionKeys"
        :toggle-text="dropdownToggleText"
        placement="bottom-end"
        multiple
        @select="emitChangedPermission"
      />
      <gl-button icon="close" category="tertiary" @click="$emit('remove')" />
    </div>
  </li>
</template>
