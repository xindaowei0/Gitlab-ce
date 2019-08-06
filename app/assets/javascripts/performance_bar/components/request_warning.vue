<script>
import { glEmojiTag } from '~/emoji';
import { GlPopover, GlSkeletonLoading } from '@gitlab/ui';

export default {
  components: {
    GlPopover,
  },
  props: {
    id: {
      type: String,
      required: true,
    },
    details: {
      type: Object,
      required: true,
    },
  },
  computed: {
    warnings() {
      const warnings = this.details.warnings;

      return warnings && warnings.length ? warnings : null;
    },
  },
  methods: {
    glEmojiTag: glEmojiTag,
  },
};
</script>
<template>
  <span v-if="warnings">
    <span :id="id" v-html="glEmojiTag('warning')" />
    <gl-popover
      :target="id"
      :content="warnings.join('\n')"
      triggers="hover focus"
    />
  </span>
</template>
