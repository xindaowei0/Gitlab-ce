<script>
import { GlEmptyState } from '@gitlab/ui';
import emptyStateSearchSvgPath from '@gitlab/svgs/dist/illustrations/empty-state/empty-search-md.svg?url';
import { __ } from '~/locale';

export default {
  name: 'ResourceListsEmptyState',
  i18n: {
    emptyStateSearchTitle: __('No results found'),
    emptyStateSearchMinLengthDescription: __('Search must be at least 3 characters.'),
    emptyStateSearchDescription: __('Edit your criteria and try again.'),
  },
  emptyStateSearchSvgPath,
  components: {
    GlEmptyState,
  },
  props: {
    search: {
      type: String,
      required: false,
      default: '',
    },
    searchHasMinimumLength: {
      type: Boolean,
      required: false,
      default: true,
    },
    title: {
      type: String,
      required: true,
    },
    description: {
      type: String,
      required: false,
      default: null,
    },
    svgPath: {
      type: String,
      required: true,
    },
  },
  computed: {
    hasSearch() {
      return Boolean(this.search);
    },
    searchDescription() {
      return this.searchHasMinimumLength && this.search.length < 3
        ? this.$options.i18n.emptyStateSearchMinLengthDescription
        : this.$options.i18n.emptyStateSearchDescription;
    },
  },
};
</script>

<template>
  <gl-empty-state
    v-if="hasSearch"
    content-class="gl-max-w-75"
    :title="$options.i18n.emptyStateSearchTitle"
    :description="searchDescription"
    :svg-path="$options.emptyStateSearchSvgPath"
  />
  <gl-empty-state
    v-else
    content-class="gl-max-w-75"
    :title="title"
    :description="description"
    :svg-path="svgPath"
  >
    <template #description>
      <slot name="description"></slot>
    </template>
    <template #actions>
      <slot name="actions"></slot>
    </template>
  </gl-empty-state>
</template>
