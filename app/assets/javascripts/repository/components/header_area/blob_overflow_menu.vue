<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownGroup,
  GlDisclosureDropdownItem,
  GlTooltipDirective,
} from '@gitlab/ui';
import { computed } from 'vue';
import { sprintf, s__, __ } from '~/locale';
import { isLoggedIn } from '~/lib/utils/common_utils';
import { keysFor, PROJECT_FILES_GO_TO_PERMALINK } from '~/behaviors/shortcuts/keybindings';
import { addShortcutsExtension } from '~/behaviors/shortcuts';
import ShortcutsBlob from '~/behaviors/shortcuts/shortcuts_blob';
import { shortcircuitPermalinkButton } from '~/blob/utils';
import BlobLinePermalinkUpdater from '~/blob/blob_line_permalink_updater';
import { SIMPLE_BLOB_VIEWER, RICH_BLOB_VIEWER } from '~/blob/components/constants';
import BlobDefaultActionsGroup from './blob_default_actions_group.vue';
import BlobButtonGroup from './blob_button_group.vue';

export const i18n = {
  dropdownLabel: __('Actions'),
  permalink: __('Permalink'),
};

export default {
  i18n,
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownGroup,
    GlDisclosureDropdownItem,
    BlobDefaultActionsGroup,
    BlobButtonGroup,
  },
  directives: {
    GlTooltipDirective,
  },
  inject: ['canModifyBlob', 'canModifyBlobWithWebIde'],
  provide() {
    return {
      canModifyBlob: computed(() => this.canModifyBlob),
      canModifyBlobWithWebIde: computed(() => this.canModifyBlobWithWebIde),
    };
  },
  props: {
    name: {
      type: String,
      required: true,
    },
    archived: {
      type: Boolean,
      required: true,
    },
    projectPath: {
      type: String,
      required: true,
    },
    path: {
      type: String,
      required: true,
    },
    rawPath: {
      type: String,
      required: true,
    },
    replacePath: {
      type: String,
      required: true,
    },
    webPath: {
      type: String,
      required: true,
    },
    richViewer: {
      type: Object,
      required: false,
      default: () => {},
    },
    simpleViewer: {
      type: Object,
      required: false,
      default: () => {},
    },
    isBinary: {
      type: Boolean,
      required: false,
      default: false,
    },
    environmentName: {
      type: String,
      required: false,
      default: null,
    },
    environmentPath: {
      type: String,
      required: false,
      default: null,
    },
    isEmpty: {
      type: Boolean,
      required: false,
      default: false,
    },
    overrideCopy: {
      type: Boolean,
      required: false,
      default: false,
    },
    isEmptyRepository: {
      type: Boolean,
      required: false,
      default: false,
    },
    canCurrentUserPushToBranch: {
      type: Boolean,
      required: true,
    },
    isUsingLfs: {
      type: Boolean,
      required: false,
      default: false,
    },
    permalinkPath: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      isLoggedIn: isLoggedIn(),
    };
  },
  computed: {
    permalinkItem() {
      return {
        text: this.$options.i18n.permalink,
        href: this.permalinkPath,
        extraAttrs: {
          'data-testid': 'permalink',
        },
      };
    },
    activeViewerType() {
      if (this.$route?.query?.plain !== '1') {
        const richViewer = document.querySelector('.blob-viewer[data-type="rich"]');
        if (richViewer) {
          return RICH_BLOB_VIEWER;
        }
      }
      return SIMPLE_BLOB_VIEWER;
    },
    viewer() {
      return this.activeViewerType === RICH_BLOB_VIEWER ? this.richViewer : this.simpleViewer;
    },
    hasRenderError() {
      return Boolean(this.viewer.renderError);
    },
    environmentTitle() {
      return sprintf(s__('BlobViewer|View on %{environmentName}'), {
        environmentName: this.environmentName,
      });
    },
    permalinkShortcutKey() {
      return keysFor(PROJECT_FILES_GO_TO_PERMALINK)[0];
    },
  },
  mounted() {
    this.initShortcuts();
    this.initLinksUpdate();
  },
  methods: {
    onCopy() {
      if (this.overrideCopy) {
        this.$emit('copy');
      }
    },
    initShortcuts() {
      shortcircuitPermalinkButton();
      addShortcutsExtension(ShortcutsBlob);
    },
    initLinksUpdate() {
      // eslint-disable-next-line no-new
      new BlobLinePermalinkUpdater(
        document.querySelector('.tree-holder'),
        '.file-line-num[data-line-number], .file-line-num[data-line-number] *',
        document.querySelectorAll('.js-data-file-blob-permalink-url, .js-blob-blame-link'),
      );
    },
  },
};
</script>
<template>
  <gl-disclosure-dropdown
    v-gl-tooltip-directive.hover="$options.i18n.dropdownLabel"
    no-caret
    icon="ellipsis_v"
    data-testid="default-actions-container"
    :toggle-text="$options.i18n.dropdownLabel"
    text-sr-only
  >
    <gl-disclosure-dropdown-group>
      <gl-disclosure-dropdown-item
        :item="permalinkItem"
        :aria-keyshortcuts="permalinkShortcutKey"
        class="js-data-file-blob-permalink-url"
      />
    </gl-disclosure-dropdown-group>
    <blob-button-group
      v-if="isLoggedIn && !archived"
      :path="path"
      :name="name"
      :replace-path="replacePath"
      :delete-path="webPath"
      :can-push-to-branch="canCurrentUserPushToBranch"
      :is-empty-repository="isEmptyRepository"
      :project-path="projectPath"
      :is-using-lfs="isUsingLfs"
    />
    <blob-default-actions-group
      :name="name"
      :path="path"
      :raw-path="rawPath"
      :active-viewer-type="activeViewerType"
      :has-render-error="hasRenderError"
      :is-binary="isBinary"
      :is-empty="isEmpty"
      :override-copy="overrideCopy"
      :environment-name="environmentName"
      :environment-path="environmentPath"
      @copy="onCopy"
    />
  </gl-disclosure-dropdown>
</template>
