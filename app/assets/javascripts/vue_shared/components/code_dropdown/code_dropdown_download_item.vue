<script>
import { GlButton, GlButtonGroup, GlDisclosureDropdownItem } from '@gitlab/ui';

export default {
  components: {
    GlButton,
    GlButtonGroup,
    GlDisclosureDropdownItem,
  },
  props: {
    items: {
      type: Array,
      required: false,
      default: () => [],
    },
    closeDropdown: {
      type: Function,
      required: true,
    },
  },
};
</script>
<template>
  <gl-disclosure-dropdown-item class="gl-px-3 gl-py-2" @action="closeDropdown">
    <gl-button-group class="gl-w-full">
      <gl-button
        v-for="(item, index) in items"
        :key="index"
        :href="item.href"
        v-bind="item.extraAttrs"
        @click="$emit('action')"
      >
        {{ item.text }}
      </gl-button>
    </gl-button-group>
  </gl-disclosure-dropdown-item>
</template>
