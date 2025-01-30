<script>
import { GlDisclosureDropdown, GlDisclosureDropdownItem, GlTooltipDirective } from '@gitlab/ui';
import { __ } from '~/locale';
import { InternalEvents } from '~/tracking';
import { FIND_FILE_BUTTON_CLICK } from '~/tracking/constants';
import Shortcuts from '~/behaviors/shortcuts/shortcuts';
import { keysFor, START_SEARCH_PROJECT_FILE } from '~/behaviors/shortcuts/keybindings';

export const i18n = {
  dropdownLabel: __('Actions'),
  compare: __('Compare'),
  findFile: __('Find file'),
};

export default {
  i18n,
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
  },
  directives: {
    GlTooltipDirective,
  },
  inject: ['comparePath'],
  computed: {
    compareItem() {
      return {
        text: i18n.compare,
        href: this.comparePath,
        extraAttrs: {
          'data-testid': 'tree-compare-control',
        },
      };
    },
    findFileItem() {
      return {
        text: i18n.findFile,
        extraAttrs: {
          'data-testid': 'tree-find-file-control',
          'aria-keyshortcuts': this.findFileShortcutKey,
        },
      };
    },
    findFileShortcutKey() {
      return keysFor(START_SEARCH_PROJECT_FILE)[0];
    },
  },
  methods: {
    handleFindFile() {
      InternalEvents.trackEvent(FIND_FILE_BUTTON_CLICK);
      Shortcuts.focusSearchFile();
    },
  },
};
</script>
<template>
  <gl-disclosure-dropdown
    v-gl-tooltip-directive="$options.i18n.dropdownLabel"
    no-caret
    icon="ellipsis_v"
    data-testid="default-actions-container"
    placement="bottom-end"
    :toggle-text="$options.i18n.dropdownLabel"
    text-sr-only
  >
    <gl-disclosure-dropdown-item v-if="comparePath" :item="compareItem" class="shortcuts-compare" />
    <gl-disclosure-dropdown-item
      :item="findFileItem"
      class="js-copy-blob-source-btn"
      @action="handleFindFile"
    />
  </gl-disclosure-dropdown>
</template>
