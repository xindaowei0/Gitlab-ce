<script>
import { GlCollapsibleListbox, GlButton } from '@gitlab/ui';
import { ACTION_NAMES } from './constants';

export default {
  name: 'SelectedResource',
  components: { GlCollapsibleListbox, GlButton },
  props: {
    resource: {
      type: Object,
      required: true,
    },
  },
  computed: {
    permissionItems() {
      return this.resource.permissions.map((permission) => ({
        text: ACTION_NAMES[permission.action] || permission.action,
        value: permission.name,
      }));
    },
  },
};
</script>

<template>
  <li class="gl-flex">
    <div>
      {{ resource.name }}
      <p class="gl-mb-0 gl-mt-2 gl-line-clamp-2 gl-text-sm gl-text-subtle">
        {{ resource.description }}
      </p>
    </div>

    <div class="gl-ml-auto">
      <gl-collapsible-listbox :items="permissionItems" multiple />
      <gl-button icon="close" category="tertiary" />
    </div>
  </li>
</template>
