<script>
import { GlBadge } from '@gitlab/ui';
import { s__ } from '~/locale';

export default {
  components: {
    GlBadge,
  },
  props: {
    cicdCatalogPath: {
      default: '',
      required: true,
      type: String,
    },
  },
  i18n: {
    badgeText: s__('CiCatalog|CI/CD Catalog project'),
  },
};
</script>

<template>
  <gl-badge class="gl-mx-0" :href="cicdCatalogPath" icon="catalog-checkmark" variant="info">
    {{ $options.i18n.badgeText }}
  </gl-badge>
</template>
