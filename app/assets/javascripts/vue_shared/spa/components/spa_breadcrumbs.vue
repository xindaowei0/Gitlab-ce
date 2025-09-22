<script>
import { GlBreadcrumb } from '@gitlab/ui';

export default {
  components: {
    GlBreadcrumb,
  },
  props: {
    staticBreadcrumbs: {
      required: true,
      type: Array,
    },
  },
  computed: {
    crumbs() {
      // Get the first matched items. Iterate over each of them and make then a breadcrumb item
      // only if they have a meta field with text in
      const { id } = this.$route.params;
      const matchedRoutes = (this.$route?.matched || [])
        .map((route) => {
          const hasMeta = route.meta && Object.keys(route.meta).length > 0;
          const to = route.parent ? { name: route.name } : { path: route.path };

          return {
            text: !hasMeta && id ? String(id) : route.meta?.text,
            to,
          };
        })
        .filter((r) => r.text);

      return [...this.staticBreadcrumbs, ...matchedRoutes];
    },
  },
};
</script>
<template>
  <gl-breadcrumb :items="crumbs" :auto-resize="false" />
</template>
