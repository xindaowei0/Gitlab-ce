<script>
import { GlEmptyState } from '@gitlab/ui';
import { __, s__ } from '~/locale';

export default {
  name: 'ProjectsListEmptyState',
  i18n: {
    emptyStateSearchTitle: __('No results found'),
    emptyStateSearchDescription: __('Edit your criteria and try again.'),
    emptyStateProjectsTitle: s__("Projects|You don't have any projects yet."),
    emptyStateProjectsDescription: s__(
      'Projects|Projects are where you can store your code, access issues, wiki, and other features of GitLab.',
    ),
  },
  components: {
    GlEmptyState,
  },
  inject: ['emptyStateSearchSvgPath', 'emptyStateProjectsSvgPath'],
  props: {
    search: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    svgPath() {
      return this.search ? this.emptyStateSearchSvgPath : this.emptyStateProjectsSvgPath;
    },
    title() {
      return this.search
        ? this.$options.i18n.emptyStateSearchTitle
        : this.$options.i18n.emptyStateProjectsTitle;
    },
    description() {
      return this.search
        ? this.$options.i18n.emptyStateSearchDescription
        : this.$options.i18n.emptyStateProjectsDescription;
    },
  },
};
</script>

<template>
  <gl-empty-state :title="title" :description="description" :svg-path="svgPath" />
</template>
