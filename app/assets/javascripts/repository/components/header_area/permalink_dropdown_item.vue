<script>
import Vue from 'vue';
import { GlDisclosureDropdownGroup, GlDisclosureDropdownItem, GlToast } from '@gitlab/ui';
import { __ } from '~/locale';
import { keysFor, PROJECT_FILES_GO_TO_PERMALINK } from '~/behaviors/shortcuts/keybindings';
import BlobLinePermalinkUpdater from '~/blob/blob_line_permalink_updater';
import { Mousetrap } from '~/lib/mousetrap';
import { moveToFilePermalink } from '~/blob/utils';
import { shouldDisableShortcuts } from '~/behaviors/shortcuts/shortcuts_toggle';

Vue.use(GlToast);
export default {
  components: {
    GlDisclosureDropdownGroup,
    GlDisclosureDropdownItem,
  },
  props: {
    permalinkPath: {
      type: String,
      required: false,
      default: null,
    },
  },
  computed: {
    permalinkShortcutKey() {
      return keysFor(PROJECT_FILES_GO_TO_PERMALINK)[0];
    },
    shortcutsDisabled() {
      return shouldDisableShortcuts();
    },
  },
  mounted() {
    this.initLinksUpdate();
    Mousetrap.bind(keysFor(PROJECT_FILES_GO_TO_PERMALINK), this.onCopyPermalink);
  },
  beforeDestroy() {
    Mousetrap.unbind(keysFor(PROJECT_FILES_GO_TO_PERMALINK), this.onCopyPermalink);
  },
  methods: {
    initLinksUpdate() {
      // eslint-disable-next-line no-new
      new BlobLinePermalinkUpdater(
        document.querySelector('.tree-holder'),
        '.file-line-num[data-line-number], .file-line-num[data-line-number] *',
        document.querySelectorAll('.js-data-file-blob-permalink-url, .js-blob-blame-link'),
      );
    },
    onCopyPermalink() {
      moveToFilePermalink();
      this.$emit('copy');
      this.$toast.show(__('Permalink copied to clipboard.'));
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown-group>
    <gl-disclosure-dropdown-item
      :aria-keyshortcuts="permalinkShortcutKey"
      data-testid="permalink"
      :data-clipboard-text="permalinkPath"
      data-clipboard-handle-tooltip="false"
      class="js-data-file-blob-permalink-url"
      @action="onCopyPermalink"
    >
      <template #list-item>
        <span class="gl-mb-2 gl-flex gl-items-center gl-justify-between">
          <span>{{ __('Copy permalink') }}</span>
          <kbd v-if="permalinkShortcutKey && !shortcutsDisabled" class="flat">{{
            permalinkShortcutKey
          }}</kbd>
        </span>
      </template>
    </gl-disclosure-dropdown-item>
  </gl-disclosure-dropdown-group>
</template>
