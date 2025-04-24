<script>
import emptyStateProjectsSvgPath from '@gitlab/svgs/dist/illustrations/empty-state/empty-projects-md.svg?url';
import ResourceListsEmptyState from '~/vue_shared/components/resource_lists/empty_state.vue';

export default {
  name: 'GroupsListEmptyState',
  emptyStateProjectsSvgPath,
  components: {
    ResourceListsEmptyState,
  },
  props: {
    search: {
      type: String,
      required: false,
      default: '',
    },
    title: {
      type: String,
      required: false,
      default: null,
    },
    description: {
      type: String,
      required: false,
      default: null,
    },
  },
};
</script>

<template>
  <resource-lists-empty-state
    content-class="gl-max-w-75"
    :search="search"
    :title="title"
    :description="description"
    :svg-path="$options.emptyStateProjectsSvgPath"
  />
</template>
