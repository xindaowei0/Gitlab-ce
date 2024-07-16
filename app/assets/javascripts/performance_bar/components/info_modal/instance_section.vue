<script>
import { s__ } from '~/locale';
import getInstanceSaas from '../../graphql/queries/get_instance_saas.query.graphql';
import InfoSection from './info_section.vue';

export default {
  components: {
    InfoSection,
  },
  data() {
    return { isInstanceSaas: null };
  },
  apollo: {
    isInstanceSaas: {
      query: getInstanceSaas,
      update(data) {
        return data?.instanceSaas;
      },
    },
  },
  computed: {
    isInstanceDataLoading() {
      return this.$apollo.queries.isInstanceSaas.loading;
    },
    instanceItems() {
      return [
        {
          property: s__('PerformanceBar|Running as SAAS'),
          value: this.isInstanceSaas,
        },
      ];
    },
  },
};
</script>
<template>
  <info-section
    :title="s__('PerformanceBar|Instance')"
    :is-loading="isInstanceDataLoading"
    :items="instanceItems"
  />
</template>
