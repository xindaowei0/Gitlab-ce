<script>
// We are using gl-breadcrumb only at the last child of the handwritten breadcrumb
// until this gitlab-ui issue is resolved: https://gitlab.com/gitlab-org/gitlab-ui/-/issues/1079
//
// See the CSS workaround in app/assets/stylesheets/pages/registry.scss when this file is changed.
import { GlBreadcrumb, GlSkeletonLoader } from '@gitlab/ui';

export default {
  components: {
    GlBreadcrumb,
    GlSkeletonLoader,
  },
  computed: {
    rootRoute() {
      return this.$router.options.routes.find((r) => r.meta.root);
    },
    detailsRoute() {
      return this.$router.options.routes.find((r) => r.name === 'details');
    },
    isRootRoute() {
      return this.$route.name === this.rootRoute.name;
    },
    detailsRouteName() {
      return this.detailsRoute.meta.nameGenerator();
    },
    isLoaded() {
      return this.isRootRoute || this.detailsRouteName;
    },
    allCrumbs() {
      const crumbs = [
        {
          text: this.rootRoute.meta.nameGenerator(),
          to: this.rootRoute.path,
        },
      ];
      if (!this.isRootRoute) {
        crumbs.push({
          text: this.detailsRouteName,
          href: this.detailsRoute.meta.path,
        });
      }
      return crumbs;
    },
  },
};
</script>

<template>
  <div v-if="!isLoaded" class="gl-flex gl-gap-3" data-testid="breadcrumbs-skeleton">
    <gl-skeleton-loader :lines="1" :width="75" :equal-width-lines="true" />
    <span class="gl-text-sm gl-text-tertiary">/</span>
    <gl-skeleton-loader :lines="1" :width="75" :equal-width-lines="true" />
  </div>
  <gl-breadcrumb v-else :key="isLoaded" :items="allCrumbs" :auto-resize="false" />
</template>
