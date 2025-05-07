<script>
import { mapActions, mapState } from 'pinia';
import { GlTooltipDirective, GlBadge, GlSearchBoxByType, GlLoadingIcon } from '@gitlab/ui';
import micromatch from 'micromatch';
import { RecycleScroller } from 'vendor/vue-virtual-scroller';
import FileRow from '~/vue_shared/components/file_row.vue';
import { FILE_SYMLINK_MODE } from '~/vue_shared/constants';
import { getModifierKey } from '~/constants';
import { s__, sprintf } from '~/locale';
import { joinPaths } from '~/lib/utils/url_utility';
import { useFiles } from '../stores/files';

export default {
  ROW_HEIGHT: 32,
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  components: {
    GlBadge,
    GlSearchBoxByType,
    RecycleScroller,
    FileRow,
    GlLoadingIcon,
  },
  inject: ['apolloProvider'],
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    currentRef: {
      type: String,
      required: true,
    },
    refType: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return { search: '' };
  },
  computed: {
    ...mapState(useFiles, ['expandedPathsMap']),
    isRootLoading() {
      return this.isDirectoryLoading('/');
    },
    apolloClient() {
      return this.apolloProvider.defaultClient;
    },
    filteredFlatFilesList() {
      const search = this.search.trim();
      if (!search) return this.flatFilesList;

      const terms = search
        .toLowerCase()
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);
      const pattern = terms.length > 1 ? `(${terms.join('|')})` : terms[0];

      return this.flatFilesList.filter((item) =>
        micromatch.contains(item.path, pattern, { nocase: true }),
      );
    },
    flatFilesList() {
      if (this.isRootLoading) return [];

      const buildList = (path, level) => {
        const contents = this.getDirectoryContents(path);
        let list = [];

        // Process trees (directories)
        contents.trees?.forEach((tree) => {
          const treePath = this.normalizePath(tree.flatPath || tree.name);
          list.push({
            id: `tree-${treePath}`,
            path: treePath,
            routerPath: joinPaths('/-/tree', this.currentRef, treePath),
            type: 'tree',
            name: tree.flatPath || tree.name,
            icon: 'folder',
            level,
            opened: Boolean(this.expandedPathsMap[treePath]),
            loading: this.isDirectoryLoading(treePath),
            isCurrentPath: this.isCurrentPath(treePath),
          });

          // Recursively add children for expanded directories
          if (this.expandedPathsMap[treePath] && !this.isDirectoryLoading(treePath))
            list = list.concat(buildList(treePath, level + 1));
        });

        // Process blobs (files)
        contents.blobs?.forEach((blob) => {
          const blobPath = this.normalizePath(blob.flatPath);
          // Determine icon based on file type
          let icon = 'doc-text';
          if (blob.mode === FILE_SYMLINK_MODE) icon = 'symlink';
          else if (blob.submodule) icon = 'archive';

          list.push({
            id: `blob-${blobPath}-${blob.sha}`,
            fileHash: blob.sha,
            path: blobPath,
            routerPath: joinPaths('/-/blob', this.currentRef, blobPath),
            name: blob.name,
            type: 'blob',
            icon,
            mode: blob.mode,
            level,
            isCurrentPath: this.isCurrentPath(blobPath),
          });
        });

        // Process submodules
        contents.submodules?.forEach((submodule) => {
          const submodulePath = this.normalizePath(submodule.flatPath || submodule.name);
          list.push({
            id: `submodule-${submodulePath}-${submodule.sha}`,
            fileHash: submodule.sha,
            path: submodulePath,
            name: submodule.name,
            type: 'submodule',
            icon: 'archive',
            level,
            isCurrentPath: this.isCurrentPath(submodulePath),
          });
        });

        return list;
      };

      return buildList('/', 0);
    },
  },
  mounted() {
    const { projectPath, apolloClient, refType } = this;
    this.initializeStore({ ref: this.currentRef, projectPath, apolloClient, refType });
    if (this.$route.params.path !== '/') this.navigateTo(this.$route.params.path);
  },
  methods: {
    ...mapActions(useFiles, [
      'initializeStore',
      'isDirectoryLoading',
      'getDirectoryContents',
      'normalizePath',
      'navigateTo',
    ]),
    isCurrentPath(path) {
      if (!this.$route.params.path) return path === '/';
      const routePath = this.normalizePath(this.$route.params.path);
      return path === routePath;
    },
  },
  searchPlaceholder: sprintf(s__('Repository|Search (e.g. *.vue) (%{modifierKey}P)'), {
    modifierKey: getModifierKey(),
  }),
};
</script>

<template>
  <div>
    <div class="gl-mb-3 gl-flex gl-items-center">
      <h5 class="gl-my-0 gl-inline-block">{{ __('Files') }}</h5>
      <gl-badge class="gl-ml-2">{{ filteredFlatFilesList.length }}</gl-badge>
    </div>
    <label for="repository-tree-search" class="sr-only">{{ $options.searchPlaceholder }}</label>
    <gl-search-box-by-type
      id="repository-tree-search"
      v-model="search"
      :placeholder="$options.searchPlaceholder"
      :clear-button-title="__('Clear search')"
      name="repository-tree-search"
      class="gl-mb-3"
    />
    <gl-loading-icon v-if="isRootLoading" />
    <div v-else class="mr-tree-list">
      <recycle-scroller
        v-if="filteredFlatFilesList?.length"
        ref="scroller"
        :items="filteredFlatFilesList"
        :item-size="$options.ROW_HEIGHT"
        :buffer="100"
        key-field="id"
      >
        <template #default="{ item }">
          <file-row
            :file="item"
            :file-url="item.routerPath"
            :level="item.level"
            :opened="item.opened"
            :loading="item.loading"
            :style="{ '--level': item.level }"
            :class="{
              'tree-list-parent': item.level > 0,
              'gl-bg-gray-50': item.isCurrentPath,
            }"
            class="!gl-mx-0"
            truncate-middle
            @clickTree="navigateTo"
          />
        </template>
      </recycle-scroller>
      <p v-else class="text-center gl-my-6">
        {{ __('No files found') }}
      </p>
    </div>
  </div>
</template>
