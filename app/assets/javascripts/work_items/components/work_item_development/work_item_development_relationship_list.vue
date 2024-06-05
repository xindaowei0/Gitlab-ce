<script>
import { GlButton } from '@gitlab/ui';
import { sprintf, __ } from '~/locale';
import { renderGFM } from '~/behaviors/markdown/render_gfm';

import WorkItemDevelopmentMrItem from './work_item_development_mr_item.vue';

const DEFAULT_RENDER_COUNT = 2;

export default {
  components: {
    WorkItemDevelopmentMrItem,
    GlButton,
  },
  props: {
    workItemDevWidget: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      showLess: true,
    };
  },
  computed: {
    list() {
      // keeping as a separate prop , will be appending with FF and branches
      return [...this.mergeRequests];
    },
    mergeRequests() {
      return this.workItemDevWidget.closingMergeRequests?.nodes || [];
    },
    hiddenItemsLabel() {
      const { numberOfHiddenItems } = this;
      return sprintf(__('+ %{numberOfHiddenItems} more'), { numberOfHiddenItems });
    },
    renderShowMoreSection() {
      return this.list.length > DEFAULT_RENDER_COUNT;
    },
    numberOfHiddenItems() {
      return this.list.length - DEFAULT_RENDER_COUNT;
    },
    uncollapsedItems() {
      const uncollapsedLength = this.showLess
        ? Math.min(this.list.length, DEFAULT_RENDER_COUNT)
        : this.list.length;
      return this.showLess ? this.list.slice(0, uncollapsedLength) : this.list;
    },
  },
  mounted() {
    renderGFM(this.$refs['list-body']);
  },
  methods: {
    itemComponent(item) {
      return this.isMergeRequest(item) ? WorkItemDevelopmentMrItem : 'li';
    },
    isMergeRequest(item) {
      return item.fromMrDescription !== undefined;
    },
    async toggleShowLess() {
      this.showLess = !this.showLess;
      await this.$nextTick();
      renderGFM(this.$refs['list-body']);
    },
    itemId(item) {
      return item.id || item.mergeRequest.id;
    },
    itemObject(item) {
      return this.isMergeRequest(item) ? item.mergeRequest : item;
    },
  },
};
</script>
<template>
  <div data-testid="work-item-dev-items-list">
    <ul ref="list-body" class="gl-list-none gl-m-0 gl-p-0 gl-mr-6 md:gl-mr-6 sm:gl-mr-0">
      <li v-for="item in uncollapsedItems" :key="itemId(item)" class="gl-mr-3">
        <component :is="itemComponent(item)" :merge-request="itemObject(item)" />
      </li>
    </ul>
    <div v-if="renderShowMoreSection" class="gl-hover-text-blue-800" data-testid="user-list-more">
      <gl-button
        category="tertiary"
        size="small"
        data-testid="user-list-more-button"
        @click="toggleShowLess"
      >
        <template v-if="showLess">
          {{ hiddenItemsLabel }}
        </template>
        <template v-else>{{ __('- show less') }}</template>
      </gl-button>
    </div>
  </div>
</template>
