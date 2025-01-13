<script>
import { GlLink, GlButton, GlTable, GlPagination } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { MAX_LIST_COUNT } from '../constants';

export default {
  i18n: {
    registerActionText: s__('ClusterAgents|Register an agent'),
    actionsLabel: __('Actions'),
    configurationLabel: s__('ClusterAgents|Configuration'),
  },
  components: {
    GlLink,
    GlButton,
    GlTable,
    GlPagination,
  },
  inject: ['canAddCluster'],
  props: {
    configs: {
      required: true,
      type: Array,
    },
    maxConfigs: {
      default: null,
      required: false,
      type: Number,
    },
  },
  data() {
    return {
      currentPage: 1,
      limit: this.maxConfigs ?? MAX_LIST_COUNT,
    };
  },
  computed: {
    fields() {
      const tdClass = '!gl-pt-3 !gl-pb-4 !gl-align-middle';
      const thClass = '!gl-border-t-0';
      return [
        {
          key: 'configuration',
          label: this.$options.i18n.configurationLabel,
          tdClass: `${tdClass} md:gl-w-4/5`,
          thClass,
        },
        {
          key: 'actions',
          label: this.$options.i18n.actionsLabel,
          tdClass,
          thClass,
        },
      ];
    },
    showPagination() {
      return !this.maxConfigs && this.configs.length > this.limit;
    },
    prevPage() {
      return Math.max(this.currentPage - 1, 0);
    },
    nextPage() {
      const nextPage = this.currentPage + 1;
      return nextPage > Math.ceil(this.configs.length / this.limit) ? null : nextPage;
    },
  },
  methods: {
    registerAgent(agent) {
      this.$emit('registerAgent', agent.name);
    },
  },
};
</script>

<template>
  <div>
    <gl-table
      :items="configs"
      :fields="fields"
      :per-page="limit"
      :current-page="currentPage"
      stacked="md"
      class="!gl-mb-4"
    >
      <template #cell(configuration)="{ item }">
        <gl-link :href="item.webPath">{{ item.path }}</gl-link>
      </template>

      <template #cell(actions)="{ item }">
        <gl-button v-if="canAddCluster" size="small" @click="registerAgent(item)">{{
          $options.i18n.registerActionText
        }}</gl-button>
      </template>
    </gl-table>

    <gl-pagination
      v-if="showPagination"
      v-model="currentPage"
      :prev-page="prevPage"
      :next-page="nextPage"
      :total-items="configs.length"
      align="center"
      class="gl-mt-5"
    />
  </div>
</template>
