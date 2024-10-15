<script>
import { marked } from 'marked';
import SafeHtml from '~/vue_shared/directives/safe_html';

export default {
  directives: {
    SafeHtml,
  },
  props: {
    content: {
      type: String,
      required: true,
    },
    isMarkdown: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      transformedContent: '',
    };
  },
  mounted() {
    this.transformedContent = this.isMarkdown
      ? marked.parse(this.content, { gfm: false })
      : this.content;
  },
};
</script>
<template>
  <span v-safe-html="transformedContent"> </span>
</template>
