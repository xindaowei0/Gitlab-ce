<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import SettingsDropdown from '~/diffs/components/settings_dropdown.vue';
import DiffStats from '~/diffs/components/diff_stats.vue';
import { sanitize } from '~/lib/dompurify';
import {
  keysFor,
  MR_COLLAPSE_ALL_FILES,
  MR_EXPAND_ALL_FILES,
} from '~/behaviors/shortcuts/keybindings';
import { Mousetrap } from '~/lib/mousetrap';

export default {
  name: 'DiffAppControls',
  components: { DiffStats, SettingsDropdown, GlButton },
  directives: {
    glTooltip: GlTooltipDirective,
  },
  props: {
    hasChanges: {
      type: Boolean,
      required: true,
    },
    diffsCount: {
      type: String,
      default: '',
      required: false,
    },
    addedLines: {
      type: Number,
      required: false,
      default: null,
    },
    removedLines: {
      type: Number,
      required: false,
      default: null,
    },
  },
  computed: {
    expandButtonInfo() {
      const keys = keysFor(MR_EXPAND_ALL_FILES);
      return {
        title: MR_EXPAND_ALL_FILES.description,
        keys,
        tooltip: sanitize(
          `${MR_EXPAND_ALL_FILES.description} <kbd class="flat gl-ml-1" aria-hidden=true>${keys[0]}</kbd>`,
        ),
      };
    },
    collapseButtonInfo() {
      const keys = keysFor(MR_COLLAPSE_ALL_FILES);
      return {
        title: MR_COLLAPSE_ALL_FILES.description,
        keys,
        tooltip: sanitize(
          `${MR_COLLAPSE_ALL_FILES.description} <kbd class="flat gl-ml-1" aria-hidden=true>${keys[0]}</kbd>`,
        ),
      };
    },
  },
  mounted() {
    Mousetrap.bind(keysFor(MR_EXPAND_ALL_FILES), this.expandAllFiles);
    Mousetrap.bind(keysFor(MR_COLLAPSE_ALL_FILES), this.collapseAllFiles);
  },
  beforeDestroy() {
    Mousetrap.unbind(keysFor(MR_EXPAND_ALL_FILES), this.expandAllFiles);
    Mousetrap.unbind(keysFor(MR_COLLAPSE_ALL_FILES), this.collapseAllFiles);
  },
  methods: {
    expandAllFiles() {
      this.$emit('expandAllFiles');
    },
    collapseAllFiles() {
      this.$emit('collapseAllFiles');
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-items-center gl-px-5">
    <template v-if="hasChanges">
      <diff-stats
        class="inline-parallel-buttons ml-auto gl-hidden md:gl-flex"
        :diff-files-count-text="diffsCount"
        :added-lines="addedLines"
        :removed-lines="removedLines"
      />
      <gl-button
        v-gl-tooltip.html="expandButtonInfo.tooltip"
        icon="expand"
        variant="default"
        class="gl-mr-3"
        :aria-label="expandButtonInfo.title"
        :aria-keyshortcuts="expandButtonInfo.keys[0]"
        @click="$emit('expandAllFiles')"
      />
      <gl-button
        v-gl-tooltip.html="collapseButtonInfo.tooltip"
        icon="collapse"
        variant="default"
        class="gl-mr-3"
        :aria-label="collapseButtonInfo.title"
        :aria-keyshortcuts="collapseButtonInfo.keys[0]"
        @click="$emit('collapseAllFiles')"
      />
    </template>
    <settings-dropdown />
  </div>
</template>
