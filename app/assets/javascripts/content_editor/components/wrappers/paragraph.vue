<script>
import { debounce } from 'lodash';
import { NodeViewWrapper, NodeViewContent } from '@tiptap/vue-2';
import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';
import EditorStateObserver from '../editor_state_observer.vue';

export default {
  name: 'ParagraphWrapper',
  components: {
    NodeViewWrapper,
    NodeViewContent,
    EditorStateObserver,
  },
  inject: ['contentEditor'],
  props: {
    getPos: {
      type: Function,
      required: true,
    },
    editor: {
      type: Object,
      required: true,
    },
    node: {
      type: Object,
      required: true,
    },
    selected: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      hasQuickAction: false,
      isRootElement: false,
      content: '',
      quickActionExplanation: '',
    };
  },
  mounted() {
    this.updateNodeView = debounce(this.updateNodeView, DEFAULT_DEBOUNCE_AND_THROTTLE_MS);
  },
  methods: {
    async updateNodeView() {
      const isRootElement =
        this.$refs.nodeViewWrapper.$el.parentElement.classList.contains('ProseMirror');

      const content = this.$refs.nodeViewContent?.$el.textContent;

      this.hasQuickAction = isRootElement && String(content).startsWith('/');
      if (!this.hasQuickAction) return;

      this.quickActionExplanation = await this.contentEditor.explainQuickAction(content);
    },
  },
};
</script>
<template>
  <editor-state-observer @transaction="updateNodeView">
    <node-view-wrapper ref="nodeViewWrapper" as="p" class="gl-relative">
      <div
        v-if="hasQuickAction"
        contenteditable="false"
        class="gl-text-sm gl-text-gray-500 gl-bg-white gl-absolute gl-p-2 gl-ml-2 -gl-top-5 !gl-mt-2 gl-str-truncated"
      >
        {{ quickActionExplanation }}
      </div>
      <node-view-content
        ref="nodeViewContent"
        :class="{
          'gl-rounded-base gl-border-solid gl-border-1 gl-border-gray-100 gl-p-3': hasQuickAction,
          '!gl-pt-4': quickActionExplanation,
        }"
      />
    </node-view-wrapper>
  </editor-state-observer>
</template>
