<script>
import { GlBadge, GlPopover } from '@gitlab/ui';

export default {
  name: 'HoverBadge',
  components: { GlBadge, GlPopover },
  props: {
    label: {
      type: String,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
    elementType: {
      type: String,
      default: 'div',
      required: false,
      validator: (value) => ['div', 'span'].includes(value),
    },
  },
  methods: {
    target() {
      return this.$refs.badge?.$el;
    },
  },
};
</script>

<template>
  <component :is="elementType">
    <gl-badge ref="badge" href="#" variant="neutral" class="gl-cursor-pointer">
      {{ label }}
    </gl-badge>
    <gl-popover
      triggers="hover focus click"
      :show-close-button="true"
      :target="target"
      :title="title"
    >
      <slot></slot>
    </gl-popover>
  </component>
</template>
