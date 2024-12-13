<script>
import VueRouter from 'vue-router';
import { GlButton, GlTab, GlTabs, GlBadge } from '@gitlab/ui';
import ModelExperimentsHeader from '~/ml/experiment_tracking/components/model_experiments_header.vue';
import DeleteButton from '~/ml/experiment_tracking/components/delete_button.vue';
import CandidateList from '~/ml/experiment_tracking/components/candidate_list.vue';
import ExperimentMetadata from '~/ml/experiment_tracking/components/experiment_metadata.vue';
import { visitUrl } from '~/lib/utils/url_utility';
import {
  ROUTE_DETAILS,
  ROUTE_CANDIDATES,
  ROUTE_PERFORMANCE,
} from '~/ml/experiment_tracking/constants';
import { s__ } from '~/locale';
import PerformanceGraph from '~/ml/experiment_tracking/components/performance_graph.vue';

import * as translations from './translations';

const routes = [
  {
    path: '/',
    name: ROUTE_DETAILS,
    component: ExperimentMetadata,
  },
  {
    path: '/candidates',
    name: ROUTE_CANDIDATES,
    component: CandidateList,
  },
  {
    path: '/performance',
    name: ROUTE_PERFORMANCE,
    component: PerformanceGraph,
  },
  { path: '*', redirect: { name: ROUTE_DETAILS } },
];

export default {
  name: 'MlExperimentsShow',
  components: {
    GlButton,
    DeleteButton,
    GlTabs,
    GlTab,
    GlBadge,
    ModelExperimentsHeader,
  },
  router: new VueRouter({
    routes,
  }),
  props: {
    experiment: {
      type: Object,
      required: true,
    },
    candidates: {
      type: Array,
      required: true,
    },
    metricNames: {
      type: Array,
      required: true,
    },
    paramNames: {
      type: Array,
      required: true,
    },
    pageInfo: {
      type: Object,
      required: true,
    },
    emptyStateSvgPath: {
      type: String,
      required: true,
    },
  },
  computed: {
    deleteButtonInfo() {
      return {
        deletePath: this.experiment.path,
        deleteConfirmationText: translations.DELETE_EXPERIMENT_CONFIRMATION_MESSAGE,
        actionPrimaryText: translations.DELETE_EXPERIMENT_PRIMARY_ACTION_LABEL,
        modalTitle: translations.DELETE_EXPERIMENT_MODAL_TITLE,
      };
    },
    tabIndex() {
      return routes.findIndex(({ name }) => name === this.$route.name);
    },
    candidatesCount() {
      return this.candidates.length;
    },
    createdMessage() {
      return s__('MlExperimentTracking|Experiment created %{timeAgo} by %{author}');
    },
  },
  methods: {
    downloadCsv() {
      const currentPath = window.location.pathname;
      const currentSearch = window.location.search;

      visitUrl(`${currentPath}.csv${currentSearch}`);
    },
    goTo(name) {
      if (name !== this.$route.name) {
        this.$router.push({ name });
      }
    },
  },
  i18n: {
    ...translations,
    PERFORMANCE_LABEL: s__('ExperimentTracking|Performance'),
    tabs: {
      metadata: s__('MlExperimentTracking|Overview'),
      candidates: s__('MlExperimentTracking|Candidates'),
      performance: s__('MlExperimentTracking|Performance'),
    },
  },
  ROUTE_DETAILS,
  ROUTE_CANDIDATES,
  ROUTE_PERFORMANCE,
};
</script>

<template>
  <div>
    <model-experiments-header :page-title="experiment.name">
      <gl-button class="gl-mr-3" @click="downloadCsv">{{
        $options.i18n.DOWNLOAD_AS_CSV_LABEL
      }}</gl-button>
      <delete-button v-bind="deleteButtonInfo" />
    </model-experiments-header>
    <gl-tabs class="gl-mt-4" :value="tabIndex">
      <gl-tab :title="$options.i18n.tabs.metadata" @click="goTo($options.ROUTE_DETAILS)" />
      <gl-tab @click="goTo($options.ROUTE_CANDIDATES)">
        <template #title>
          {{ $options.i18n.tabs.candidates }}
          <gl-badge class="gl-tab-counter-badge">{{ candidatesCount }}</gl-badge>
        </template>
      </gl-tab>
      <gl-tab :title="$options.i18n.PERFORMANCE_LABEL" @click="goTo($options.ROUTE_PERFORMANCE)" />
    </gl-tabs>

    <router-view
      :experiment="experiment"
      :candidates="candidates"
      :metric-names="metricNames"
      :param-names="paramNames"
      :page-info="pageInfo"
      :empty-state-svg-path="emptyStateSvgPath"
    />
  </div>
</template>
