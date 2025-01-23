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
  <div>
    <template v-for="(ideGroup, ideGroupIndex) in items">
      <gl-disclosure-dropdown-item
        v-if="ideGroup.type === 'button-group'"
        :key="ideGroupIndex"
        class="gl-mb-3 gl-flex gl-w-full gl-items-center gl-justify-between gl-px-4 gl-py-2"
        @action="closeDropdown"
      >
        <span class="gl-min-w-0">{{ ideGroup.text }}</span>
        <gl-button-group>
          <gl-button
            v-for="(ideOption, ideOptionIndex) in ideGroup.items"
            :key="ideOptionIndex"
            :href="ideOption.href"
            target="_blank"
            size="small"
          >
            {{ ideOption.text }}
          </gl-button>
        </gl-button-group>
      </gl-disclosure-dropdown-item>
      <gl-disclosure-dropdown-item
        v-else-if="ideGroup.type === 'button'"
        :key="ideGroupIndex"
        :item="ideGroup"
        @action="closeDropdown"
      />
    </template>
  </div>
</template>
