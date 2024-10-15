<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { __ } from '~/locale';
import Shortcuts from '~/behaviors/shortcuts/shortcuts';
import { shouldDisableShortcuts } from '~/behaviors/shortcuts/shortcuts_toggle';
import { keysFor, START_SEARCH_PROJECT_FILE } from '~/behaviors/shortcuts/keybindings';
import { sanitize } from '~/lib/dompurify';
import { InternalEvents } from '~/tracking';
import { FIND_FILE_BUTTON_CLICK } from '~/tracking/constants';
import { escapeFileUrl, visitUrl, joinPaths, webIDEUrl } from '~/lib/utils/url_utility';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import { generateRefDestinationPath } from '~/repository/utils/ref_switcher_utils';
import RefSelector from '~/ref/components/ref_selector.vue';
import Breadcrumbs from '~/repository/components/header_area/breadcrumbs.vue';
import BlobControls from '~/repository/components/header_area/blob_controls.vue';

export default {
  name: 'HeaderArea',
  i18n: {
    compare: __('Compare'),
    findFile: __('Find file'),
    history: __('History'),
  },
  buttonClassList: 'sm:gl-w-auto gl-w-full sm:gl-mt-0 gl-mt-3',
  components: {
    GlButton,
    RefSelector,
    Breadcrumbs,
    BlobControls,
    WebIdeLink: () => import('ee_else_ce/vue_shared/components/web_ide_link.vue'),
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: [
    'canCollaborate',
    'canEditTree',
    'canPushCode',
    'originalBranch',
    'selectedBranch',
    'newBranchPath',
    'newTagPath',
    'newBlobPath',
    'forkNewBlobPath',
    'forkNewDirectoryPath',
    'forkUploadBlobPath',
    'uploadPath',
    'newDirPath',
    'projectRootPath',
    'comparePath',
    'webIdePromoPopoverImg',
  ],
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    refType: {
      type: String,
      required: false,
      default: null,
    },
    historyLink: {
      type: String,
      required: true,
    },
    projectId: {
      type: String,
      required: true,
    },
    refSelectorValue: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    isTreeView() {
      return this.$route.name !== 'blobPathDecoded';
    },
    historyPath() {
      const url = new URL(window.location.href);
      url.pathname = `${this.historyLink}/${
        this.$route.params.path ? escapeFileUrl(this.$route.params.path) : ''
      }`;
      url.searchParams.set('ref_type', this.$route.meta.refType || this.$route.query.ref_type);

      return url.href;
    },
    getRefType() {
      return this.$route.query.ref_type;
    },
    currentPath() {
      return this.$route.params.path;
    },
    refSelectorQueryParams() {
      return {
        sort: 'updated_desc',
      };
    },
    webIDEUrl() {
      return this.isTreeView
        ? joinPaths(
            '/',
            this.projectPath,
            'edit',
            this.ref,
            '-',
            this.$route?.params.path || '',
            '/',
          )
        : webIDEUrl;
    },
    projectIdAsNumber() {
      return getIdFromGraphQLId(this.projectId);
    },
    findFileTooltip() {
      const { description } = START_SEARCH_PROJECT_FILE;
      const key = this.findFileShortcutKey;
      return shouldDisableShortcuts()
        ? null
        : sanitize(`${description} <kbd class="flat gl-ml-1" aria-hidden=true>${key}</kbd>`);
    },
    findFileShortcutKey() {
      return keysFor(START_SEARCH_PROJECT_FILE)[0];
    },
  },
  methods: {
    onInput(selectedRef) {
      visitUrl(generateRefDestinationPath(this.projectRootPath, this.originalBranch, selectedRef));
    },
    handleFindFile() {
      InternalEvents.trackEvent(FIND_FILE_BUTTON_CLICK);
      Shortcuts.focusSearchFile();
    },
  },
};
</script>

<template>
  <section class="nav-block gl-flex gl-flex-col gl-items-stretch sm:gl-flex-row">
    <div class="tree-ref-container mb-2 mb-md-0 gl-flex gl-flex-wrap gl-gap-2">
      <ref-selector
        class="tree-ref-holder gl-max-w-26"
        data-testid="ref-dropdown-container"
        :project-id="projectId"
        :value="refSelectorValue"
        use-symbolic-ref-names
        :query-params="refSelectorQueryParams"
        @input="onInput"
      />
      <breadcrumbs
        class="js-repo-breadcrumbs"
        :current-path="currentPath"
        :ref-type="getRefType"
        :can-collaborate="canCollaborate"
        :can-edit-tree="canEditTree"
        :can-push-code="canPushCode"
        :original-branch="originalBranch"
        :selected-branch="selectedBranch"
        :new-branch-path="newBranchPath"
        :new-tag-path="newTagPath"
        :new-blob-path="newBlobPath"
        :fork-new-blob-path="forkNewBlobPath"
        :fork-new-directory-path="forkNewDirectoryPath"
        :fork-upload-blob-path="forkUploadBlobPath"
        :upload-path="uploadPath"
        :new-dir-path="newDirPath"
      />
    </div>

    <!-- Tree controls -->
    <div v-if="isTreeView" class="tree-controls gl-mb-3 gl-flex gl-flex-wrap gl-gap-3 sm:gl-mb-0">
      <!-- EE: = render_if_exists 'projects/tree/lock_link' -->
      <gl-button
        v-if="comparePath"
        data-testid="tree-compare-control"
        :href="comparePath"
        class="shortcuts-compare"
        >{{ $options.i18n.compare }}</gl-button
      >
      <gl-button :href="historyPath" data-testid="tree-history-control">{{
        $options.i18n.history
      }}</gl-button>
      <gl-button
        v-gl-tooltip.html="findFileTooltip"
        :aria-keyshortcuts="findFileShortcutKey"
        data-testid="tree-find-file-control"
        :class="$options.buttonClassList"
        @click="handleFindFile"
      >
        {{ $options.i18n.findFile }}
      </gl-button>
      <!-- web ide -->
      <web-ide-link
        class="gl-w-full sm:gl-w-auto"
        :project-id="projectIdAsNumber"
        :project-path="projectPath"
        :is-blob="!isTreeView"
        :show-edit-button="!isTreeView"
        :web-ide-url="webIDEUrl"
        :web-ide-promo-popover-img="webIdePromoPopoverImg"
        disable-fork-modal
        v-on="$listeners"
      />
      <!-- code + mobile panel -->
    </div>

    <!-- Blob controls -->
    <blob-controls :project-path="projectPath" :ref-type="getRefType" />
  </section>
</template>
