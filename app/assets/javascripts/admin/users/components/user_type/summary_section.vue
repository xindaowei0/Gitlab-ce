<script>
import { GlIcon } from '@gitlab/ui';

export default {
  components: { GlIcon },
  props: {
    icon: {
      type: String,
      required: true,
    },
    name: {
      type: String,
      required: true,
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-gap-2">
    <gl-icon class="gl-mt-1 gl-shrink-0" :name="icon" />
    <div>
      {{ name }}
      <ul v-if="$scopedSlots.list" class="gl-mb-0 gl-pl-5 gl-text-subtle">
        <slot name="list"></slot>
      </ul>
      <div v-else>
        <slot>
          <gl-icon name="check" variant="success" />
          <span class="gl-text-subtle">{{ s__('AdminUsers|Full read and write access') }}</span>
        </slot>
      </div>
    </div>
  </div>
</template>
