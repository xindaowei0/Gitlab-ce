<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { sanitize } from '~/lib/dompurify';
import { __ } from '~/locale';
import toast from '~/vue_shared/plugins/global_toast';

export default {
  name: 'ClipboardButton',
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  components: {
    GlButton,
  },
  props: {
    text: {
      type: String,
      required: true,
    },
    gfm: {
      type: String,
      required: false,
      default: null,
    },
    title: {
      type: String,
      required: true,
    },
    tooltipPlacement: {
      type: String,
      required: false,
      default: 'top',
    },
    cssClass: {
      type: String,
      required: false,
      default: null,
    },
    category: {
      type: String,
      required: false,
      default: 'secondary',
    },
    size: {
      type: String,
      required: false,
      default: 'medium',
    },
    variant: {
      type: String,
      required: false,
      default: 'default',
    },
  },
  data() {
    return {
      id: uniqueId('clipboard-button-'),
    };
  },
  computed: {
    clipboardText() {
      return this.gfm ? JSON.stringify({ text: this.text, gfm: this.gfm }) : this.text;
    },
    sanitizedTitle() {
      return sanitize(this.title);
    },
  },
  methods: {
    async copyToClipboard() {
      try {
        await navigator.clipboard.writeText(this.clipboardText);
        toast(__('Copied'));
      } catch {
        toast(__('Copy failed. Please manually copy the value.'));
      }
    },
  },
};
</script>

<template>
  <gl-button
    :id="id"
    ref="copyButton"
    v-gl-tooltip.hover.focus="{ placement: tooltipPlacement }"
    :class="cssClass"
    :title="sanitizedTitle"
    :aria-label="sanitizedTitle"
    :category="category"
    :size="size"
    icon="copy-to-clipboard"
    :variant="variant"
    @click="copyToClipboard"
    v-on="$listeners"
  >
    <slot></slot>
  </gl-button>
</template>
