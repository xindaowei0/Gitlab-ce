<script>
import CommitFilteredSearch from './commit_filtered_search.vue';
import CommitListBreadcrumb from './commit_list_breadcrumb.vue';

export default {
  name: 'CommitHeader',
  components: {
    CommitFilteredSearch,
    CommitListBreadcrumb,
  },
};
</script>

<template>
  <div>
    <commit-list-breadcrumb />
    <h1 class="gl-text-size-h1">{{ __('Commits') }}</h1>
    <commit-filtered-search class="gl-mt-5" @filter="$emit('filter', $event)" />
  </div>
</template>
