<script>
import { n__, s__ } from '~/locale';
import MetadataItem from '~/vue_shared/components/registry/metadata_item.vue';
import PageHeading from '~/vue_shared/components/page_heading.vue';

export default {
  name: 'PackageTitle',
  components: {
    MetadataItem,
    PageHeading,
  },
  props: {
    count: {
      type: Number,
      required: false,
      default: null,
    },
    helpUrl: {
      type: String,
      required: true,
    },
  },
  computed: {
    showPackageCount() {
      return Number.isInteger(this.count);
    },
    packageAmountText() {
      return n__(`%d Package`, `%d Packages`, this.count);
    },
  },
  i18n: {
    LIST_TITLE_TEXT: s__('PackageRegistry|Package registry'),
  },
};
</script>

<template>
  <page-heading :heading="$options.i18n.LIST_TITLE_TEXT">
    <template #description>
      <metadata-item v-if="showPackageCount" icon="package" :text="packageAmountText" />
    </template>
    <template #actions>
      <slot name="settings-link"></slot>
    </template>
  </page-heading>
</template>
