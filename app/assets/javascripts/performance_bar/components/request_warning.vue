<script>
import { glEmojiTag } from '~/emoji';
import { GlPopover, GlSkeletonLoading } from '@gitlab/ui';

export default {
  components: {
    GlPopover,
  },
  props: {
    currentRequest: {
      type: Object,
      required: true,
    },
    popover: {
      type: Boolean,
      default: true,
    },
  },
  computed: {
    id() {
      if (this.popover) {
        return `performance-bar-warning-${this.currentRequest.id}`;
      }

      return '';
    },
  },
  methods: {
    glEmojiTag: glEmojiTag,
  },
};
</script>
<template>
  <span v-if="currentRequest.warnings && currentRequest.warnings.length">
    <span :id="id" v-html="glEmojiTag('warning')"/>
    <gl-popover
      v-if="popover"
      :target="id"
      :content="currentRequest.warnings.join('\n')"
      triggers="hover focus"
    />
  </span>
</template>
