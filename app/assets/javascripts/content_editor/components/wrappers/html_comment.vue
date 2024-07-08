<script>
import { NodeViewWrapper } from '@tiptap/vue-2';
import SafeHtml from '~/vue_shared/directives/safe_html';

export default {
  name: 'HTMLCommentWrapper',
  components: {
    NodeViewWrapper,
  },
  directives: {
    SafeHtml,
  },
  inject: ['contentEditor'],
  props: {
    node: {
      type: Object,
      required: true,
    },
    selected: {
      type: Boolean,
      required: true,
    },
  },
};
</script>
<template>
  <node-view-wrapper
    as="div"
    class="content-editor-placeholder-container gl-rounded-base gl-border-dashed gl-border-1 gl-border-gray-100 gl-p-3 gl-relative !gl-cursor-pointer"
    :class="{ '!gl-border-blue-400 !gl-border-solid': selected }"
  >
    <span contenteditable="false" class="!gl-whitespace-pre-wrap gl-italic gl-cursor-pointer">{{
      node.attrs.description
    }}</span>
  </node-view-wrapper>
</template>
