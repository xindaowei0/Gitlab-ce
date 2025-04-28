<script>
import {
  GlTooltipDirective,
  GlBadge,
  GlButtonGroup,
  GlButton,
  GlSearchBoxByType,
} from '@gitlab/ui';
import { getModifierKey } from '~/constants';
import { __, s__, sprintf } from '~/locale';

const MODIFIER_KEY = getModifierKey();
export default {
  i18n: {
    header: __('Files'),
    listViewToggleTitle: __('List view'),
    treeViewToggleTitle: __('Tree view'),
    clearSearchBtnTitle: __('Clear search'),
    noFilesEmptyState: __('No files found'),
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  components: {
    GlBadge,
    GlButtonGroup,
    GlButton,
    GlSearchBoxByType,
  },
  props: {
    totalFilesCount: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      search: '',
      renderTreeList: false,
    };
  },
  methods: {
    setRenderTreeList(renderTreeList) {
      this.renderTreeList = renderTreeList;
    },
  },
  searchPlaceholder: sprintf(s__('Repository|Search (e.g. *.vue) (%{MODIFIER_KEY}P)'), {
    MODIFIER_KEY,
  }),
};
</script>

<template>
  <div class="tree-list-holder gl-flex gl-flex-col">
    <div class="gl-mb-3 gl-flex gl-items-center">
      <h5 class="gl-my-0 gl-inline-block">{{ $options.i18n.header }}</h5>
      <gl-badge class="gl-ml-2" data-testid="file-count">{{ totalFilesCount }}</gl-badge>
      <gl-button-group class="gl-ml-auto">
        <gl-button
          v-gl-tooltip.hover
          icon="list-bulleted"
          :selected="!renderTreeList"
          :title="$options.i18n.listViewToggleTitle"
          :aria-label="$options.i18n.listViewToggleTitle"
          @click="setRenderTreeList(false)"
        />
        <gl-button
          v-gl-tooltip.hover
          icon="file-tree"
          :selected="renderTreeList"
          :title="$options.i18n.treeViewToggleTitle"
          :aria-label="$options.i18n.treeViewToggleTitle"
          @click="setRenderTreeList(true)"
        />
      </gl-button-group>
    </div>
    <label for="repository-tree-search" class="sr-only">{{ $options.searchPlaceholder }}</label>
    <gl-search-box-by-type
      id="repository-tree-search"
      v-model="search"
      :placeholder="$options.searchPlaceholder"
      :clear-button-title="$options.i18n.clearSearchBtnTitle"
      name="repository-tree-search"
      class="gl-mb-3"
    />
    <div>
      <!-- TODO: implement recycle-scroller + list files (file-row components) -->
      <p class="text-center gl-my-6">
        {{ $options.i18n.noFilesEmptyState }}
      </p>
    </div>
  </div>
</template>
