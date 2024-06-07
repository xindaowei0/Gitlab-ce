<script>
import { GlButton } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { sidebarEntriesToTree } from '../utils';
import WikiSidebarEntry from './wiki_sidebar_entry.vue';

const SIDEBAR_LIMIT = 15;

export default {
  components: {
    WikiSidebarEntry,
    GlButton,
  },
  inject: ['sidebarPagesApi', 'hasCustomSidebar', 'viewAllPagesPath'],
  props: {},

  data() {
    return {
      entries: [],
      totalCount: 0,
    };
  },

  async mounted() {
    const { data: entries } = await axios.get(this.sidebarPagesApi);

    this.entries = sidebarEntriesToTree(entries.slice(0, SIDEBAR_LIMIT));
    this.totalCount = entries.length;
  },
  SIDEBAR_LIMIT,
};
</script>
<template>
  <div>
    <ul class="wiki-pages" :class="{ 'gl-border-b !gl-pb-3': hasCustomSidebar }">
      <wiki-sidebar-entry v-for="(entry, index) in entries" :key="index" :page="entry" />
    </ul>
    <div
      v-if="totalCount > $options.SIDEBAR_LIMIT"
      class="gl-text-secondary gl-mt-3 gl-ml-3 gl-inline-block"
    >
      {{ sprintf(s__('Wiki|+ %{count} more'), { count: totalCount - $options.SIDEBAR_LIMIT }) }}
      <span class="gl-px-2">&middot;</span>
    </div>
    <gl-button
      v-if="totalCount"
      category="tertiary"
      size="small"
      variant="link"
      data-testid="view-all-pages-button"
      :href="viewAllPagesPath"
      :class="totalCount <= $options.SIDEBAR_LIMIT ? 'gl-ml-3 gl-mt-3' : 'gl-mt-n1 gl-inline-block'"
    >
      {{ s__('Wiki|View all pages') }}
    </gl-button>
    <div v-else class="gl-ml-3 gl-mt-3 gl-text-secondary">
      {{ s__('Wiki|There are no pages in this wiki yet') }}
    </div>
  </div>
</template>
