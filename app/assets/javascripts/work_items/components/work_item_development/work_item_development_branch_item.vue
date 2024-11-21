<script>
import { GlIcon, GlTooltip, GlLink } from '@gitlab/ui';

export default {
  components: {
    GlIcon,
    GlTooltip,
    GlLink,
  },
  props: {
    itemContent: {
      type: Object,
      required: true,
    },
  },
};
</script>

<template>
  <div
    ref="flagInfo"
    class="gl-grid-cols-[auto, 1fr] gl-grid gl-w-fit gl-gap-2 gl-gap-5 gl-p-2 gl-pl-0 gl-pr-3"
  >
    <gl-link
      :href="itemContent.comparePath"
      class="gl-truncate gl-text-primary hover:gl-text-primary hover:gl-underline"
    >
      <gl-icon name="branch" class="gl-text-gray-500" />
      {{ itemContent.name }}
    </gl-link>
    <gl-tooltip :target="() => $refs.flagInfo" placement="top">
      <span class="gl-inline-block gl-font-bold"> {{ __('Branch') }} </span>
      <span class="gl-inline-block">{{ itemContent.name }}</span>
    </gl-tooltip>
  </div>
</template>
