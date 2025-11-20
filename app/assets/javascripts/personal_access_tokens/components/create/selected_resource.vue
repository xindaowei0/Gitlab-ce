<script>
import { GlCollapsibleListbox, GlButton } from '@gitlab/ui';
import { s__ } from '~/locale';
import { ACTION_NAMES } from './constants';

export default {
  name: 'SelectedResource',
  components: { GlCollapsibleListbox, GlButton },
  model: {
    prop: 'selectedPermissions',
  },
  props: {
    resource: {
      type: Object,
      required: true,
    },
    selectedPermissions: {
      type: Array,
      required: false,
      default: () => [],
    },
  },
  computed: {
    dropdownItems() {
      return this.resource.permissions.map((permission) => ({
        text: ACTION_NAMES[permission.action] || permission.action,
        value: permission.name,
      }));
    },
    dropdownToggleText() {
      const set = new Set(this.selectedPermissions);

      // TODO: Is there a way to localize a comma-delimited list?
      return this.selectedPermissions.length
        ? this.dropdownItems
            .filter(({ value }) => set.has(value))
            .map(({ text }) => text)
            .join(', ')
        : s__('AccessTokens|Select permission');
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
        :selected="selectedPermissions"
        :toggle-text="dropdownToggleText"
        placement="bottom-end"
        multiple
        @select="$emit('input', $event)"
      />
      <gl-button icon="close" category="tertiary" @click="$emit('remove', resource)" />
    </div>
  </li>
</template>
