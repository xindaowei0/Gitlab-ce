<script>
import { GlBadge, GlPopover, GlLink } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import LocalStorageSync from '~/vue_shared/components/local_storage_sync.vue';

export default {
  components: {
    GlBadge,
    GlPopover,
    GlLink,
    LocalStorageSync,
  },
  props: {
    target: {
      type: String,
      required: true,
    },
    value: {
      type: Boolean,
      required: false,
      default: true,
    },
  },
  data() {
    return {
      isFocused: false,
    };
  },
  mounted() {
    // Listen for focus events on the markdown textarea
    this.addFocusListeners();
  },
  beforeDestroy() {
    this.removeFocusListeners();
  },
  methods: {
    helpPagePath,
    setValue(val) {
      this.$emit('input', val);
    },
    onFocus() {
      this.isFocused = true;
    },
    addFocusListeners() {
      // Find the markdown textarea and listen for focus events
      const textArea = this.getMarkdownTextArea();
      if (textArea) {
        textArea.addEventListener('focus', this.onFocus);
      }
    },
    removeFocusListeners() {
      const textArea = this.getMarkdownTextArea();
      if (textArea) {
        textArea.removeEventListener('focus', this.onFocus);
      }
    },
    getMarkdownTextArea() {
      // Look for the markdown textarea in the current context
      return document.querySelector('.md-area textarea');
    },
  },
};
</script>
<template>
  <local-storage-sync :value="value" storage-key="glql-popover-visible" @input="setValue">
    <gl-popover
      v-if="isFocused && value"
      ref="glqlPopover"
      placement="bottom"
      boundary="viewport"
      :target="target"
      triggers="manual"
      :show-close-button="true"
      :show="value"
      :css-classes="['glql-popover']"
      @hidden="setValue(false)"
    >
      <template #title>
        <div class="gl-flex gl-items-center gl-justify-between gl-gap-3">
          {{ __('Introducing embedded views') }}
          <gl-badge
            variant="info"
            size="small"
            target="_blank"
            :href="helpPagePath('user/glql/_index')"
          >
            {{ __('New') }}
          </gl-badge>
        </div>
      </template>
      <template #default>
        <p>
          {{
            __(
              'Create dynamic tables and lists powered by GitLab Query Language (GLQL) to track issues, epics, and merge requests in real time.',
            )
          }}
        </p>
        <gl-link
          data-testid="glql-popover-link"
          :href="helpPagePath('user/glql/_index')"
          target="_blank"
        >
          {{ __('Get started with embedded views') }}
        </gl-link>
      </template>
    </gl-popover>
  </local-storage-sync>
</template>
