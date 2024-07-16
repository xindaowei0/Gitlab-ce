<script>
import { GlLoadingIcon } from '@gitlab/ui';
import { validateInfoSectionItemsProp } from '../../utils';

export default {
  components: {
    GlLoadingIcon,
  },
  props: {
    isLoading: {
      type: Boolean,
      required: false,
      default: false,
    },
    items: {
      type: Array,
      required: false,
      default: () => [],
      validator: validateInfoSectionItemsProp,
    },
    title: {
      type: String,
      required: true,
    },
  },
  methods: {
    formatText(item) {
      return `${item.property}:`;
    },
  },
};
</script>
<template>
  <div class="gl-display-flex gl-gap-2 gl-flex-direction-column">
    <strong class="gl-font-weight-bold gl-border-b gl-w-full gl-mb-4 gl-font-lg">{{
      title
    }}</strong>
    <gl-loading-icon v-if="isLoading" />
    <div v-else>
      <slot></slot>
      <ul>
        <li v-for="item in items" :key="item.property">
          <strong class="gl-font-weight-semibold">{{ formatText(item) }}</strong>
          {{ item.value }}
        </li>
      </ul>
    </div>
  </div>
</template>
class="gl-px-2!"
