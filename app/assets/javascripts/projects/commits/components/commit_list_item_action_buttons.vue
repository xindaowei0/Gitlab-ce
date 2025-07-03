<script l>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';
import ExpandCollapseButton from '~/projects/commits/components/expand_collapse_button.vue';

export default {
  name: 'CommitListItemActionButtons',
  components: {
    ExpandCollapseButton,
    ClipboardButton,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    commit: {
      type: Object,
      required: true,
    },
    isCollapsed: {
      type: Boolean,
      required: true,
    },
    anchorId: {
      type: String,
      required: false,
      default: '',
    },
  },
};
</script>

<template>
  <div class="gl-hidden gl-items-center sm:gl-flex">
    <gl-button
      label
      class="-gl-mr-2 !gl-bg-transparent gl-font-monospace dark:!gl-bg-strong"
      category="tertiary"
      size="small"
      >{{ commit.shortId }}
    </gl-button>
    <clipboard-button
      :text="commit.sha"
      :title="__('Copy commit SHA')"
      category="tertiary"
      size="small"
    />
    <gl-button
      category="tertiary"
      size="small"
      icon="folder-open"
      :href="commit.webUrl"
      :aria-label="__('Browse commit files')"
      class="gl-ml-4 gl-mr-5"
    />
    <div class="gl-border-l gl-border-l-section">
      <expand-collapse-button
        :is-collapsed="isCollapsed"
        :anchor-id="anchorId"
        @click="$emit('click')"
      />
    </div>
  </div>
</template>
