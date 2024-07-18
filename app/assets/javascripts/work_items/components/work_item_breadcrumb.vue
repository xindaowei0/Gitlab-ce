<script>
import { GlBreadcrumb } from '@gitlab/ui';
import { s__ } from '~/locale';
import { ROUTES } from '../constants';

export const BREADCRUMB_LABELS = {
  workItemList: s__('WorkItem|Work items'),
  new: s__('Workspaces|Create a new work item'),
};

export default {
  components: {
    GlBreadcrumb,
  },
  computed: {
    crumbs() {
      const crumbs = [
        {
          text: BREADCRUMB_LABELS[ROUTES.index],
          to: ROUTES.index,
        },
      ];

      if (this.$route.name === ROUTES.new) {
        crumbs.push({
          text: BREADCRUMB_LABELS[ROUTES.new],
          to: ROUTES.new,
        });
      }

      if (this.$route.name === ROUTES.workItem) {
        crumbs.push({
          text: `#${this.$route.params.iid}`,
          to: this.$route.path,
        });
      }

      return crumbs;
    },
  },
};
</script>

<template>
  <gl-breadcrumb :items="crumbs" :auto-resize="false" />
</template>
