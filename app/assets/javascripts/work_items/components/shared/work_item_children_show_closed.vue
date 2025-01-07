<script>
import { GlButton } from '@gitlab/ui';
import { __, sprintf } from '~/locale';

export default {
  components: {
    GlButton,
  },
  props: {
    closedItems: {
      type: Number,
      required: true,
    },
  },
  computed: {
    buttonText() {
      const itemText = this.closedItems === 1 ? __('item') : __('items');
      return sprintf(__('Show %{count} closed %{itemText}'), {
        count: this.closedItems,
        itemText,
      });
    },
  },
};
</script>

<template>
  <div class="gl-flex">
    <gl-button category="tertiary" variant="confirm" @click="$emit('show-closed')">
      {{ buttonText }}
    </gl-button>
  </div>
</template>
