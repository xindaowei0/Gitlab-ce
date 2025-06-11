<!-- eslint-disable vue/multi-word-component-names -->
<script>
import { GlIcon, GlBadge } from '@gitlab/ui';
import { highCountTrim } from '~/lib/utils/text_utility';

export default {
  components: {
    GlIcon,
    GlBadge,
  },
  props: {
    count: {
      type: [Number, String],
      required: true,
    },
    href: {
      type: String,
      required: false,
      default: null,
    },
    icon: {
      type: String,
      required: true,
    },
    label: {
      type: String,
      required: true,
    },
  },
  computed: {
    ariaLabel() {
      return `${this.label} ${this.count}`;
    },
    component() {
      return this.href ? 'a' : 'button';
    },
    formattedCount() {
      if (Number.isFinite(this.count)) {
        return highCountTrim(this.count);
      }
      return this.count;
    },
  },
};
</script>

<template>
  <component
    :is="component"
    :aria-label="ariaLabel"
    :href="href"
    class="user-items gl-relative gl-block gl-grow gl-whitespace-nowrap gl-rounded-base gl-bg-transparent gl-p-[6px] gl-text-center gl-text-default hover:gl-no-underline"
  >
    <gl-icon aria-hidden="true" :name="icon" />
    <gl-badge
      v-if="count"
      variant="danger"
      aria-hidden="true"
      class="active-count gl-absolute gl-ml-1 gl-h-3 gl-w-3 !gl-px-2 !gl-py-0 gl-text-[0px] gl-font-semibold gl-top-[5.5px] gl-right-[2.5px]"
      >{{ formattedCount }}</gl-badge
    >
  </component>
</template>
