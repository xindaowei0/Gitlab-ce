<script>
import { GlAlert, GlButton, GlEmptyState, GlModalDirective } from '@gitlab/ui';
import { s__, sprintf } from '~/locale';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import ModelExperimentsHeader from '~/ml/experiment_tracking/components/model_experiments_header.vue';
import ExperimentsTable from '~/ml/experiment_tracking/components/experiments_table.vue';
import SearchableTable from '~/ml/model_registry/components/searchable_table.vue';
import getExperimentsQuery from '~/ml/experiment_tracking/graphql/queries/get_experiments.query.graphql';
import { MLFLOW_USAGE_MODAL_ID, BASE_SORT_FIELDS } from '../constants';

const GRAPHQL_PAGE_SIZE = 20;

export default {
  name: 'MlExperimentsIndexApp',
  components: {
    GlAlert,
    GlButton,
    GlEmptyState,
    ModelExperimentsHeader,
    SearchableTable,
  },
  directives: {
    GlModal: GlModalDirective,
  },
  provide() {
    return {
      mlflowTrackingUrl: this.mlflowTrackingUrl,
    };
  },
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    emptyStateSvgPath: {
      type: String,
      required: true,
    },
    mlflowTrackingUrl: {
      type: String,
      required: false,
      default: '',
    },
  },
  apollo: {
    experiments: {
      query: getExperimentsQuery,
      variables() {
        return this.queryVariables;
      },
      update(data) {
        return data?.project?.mlExperiments ?? [];
      },
      error(error) {
        this.handleError(error);
      },
      skip() {
        return this.skipQueries;
      },
    },
  },
  data() {
    return {
      ExperimentsTable,
      experiments: [],
      errorMessage: '',
      skipQueries: true,
      queryVariables: undefined,
    };
  },
  computed: {
    pageInfo() {
      return this.experiments?.pageInfo ?? {};
    },
    tableItems() {
      return this.items.map((exp) => ({
        nameColumn: {
          name: exp.name,
          path: exp.path,
        },
        candidateCountColumn: exp.candidateCount,
        creatorColumn: { ...exp.creator, iid: getIdFromGraphQLId(exp.creator.id) },
        lastActivityColumn: exp.updatedAt,
      }));
    },
    items() {
      return this.experiments?.nodes ?? [];
    },
    count() {
      return this.experiments?.count ?? 0;
    },
    isLoading() {
      return this.$apollo.queries.experiments.loading;
    },
  },
  methods: {
    fetchPage(variables) {
      this.errorMessage = '';

      // Handle GraphQL enum values - convert to uppercase
      this.queryVariables = {
        fullPath: this.projectPath,
        first: GRAPHQL_PAGE_SIZE,
        ...variables,
        orderBy: variables.orderBy?.toUpperCase() || 'CREATED_AT',
        sort: variables.sort?.toUpperCase() || 'DESC',
      };

      this.skipQueries = false;

      this.$apollo.queries.experiments.fetchMore({});
    },
    handleError(error) {
      this.errorMessage = sprintf(
        s__('MlExperimentTracking|Failed to load experiments with error: %{error}'),
        { error: error.message },
      );
      Sentry.captureException(error);
    },
  },
  i18n: {
    createUsingMlflowLabel: s__('MlExperimentTracking|Create an experiment using MLflow'),
    emptyStateTitleLabel: s__('MlExperimentTracking|Get started with model experiments!'),
    titleLabel: s__('MlExperimentTracking|Model experiments'),
    emptyStateDescriptionLabel: s__(
      'MlExperimentTracking|Experiments keep track of comparable model runs, and determine which parameters provides the best performance.',
    ),
  },
  sortableFields: BASE_SORT_FIELDS,
  mlflowModalId: MLFLOW_USAGE_MODAL_ID,
};
</script>

<template>
  <div>
    <model-experiments-header :page-title="$options.i18n.titleLabel" :count="count" />

    <searchable-table
      show-search
      :table="ExperimentsTable"
      :items="tableItems"
      :page-info="pageInfo"
      :error-message="errorMessage"
      :is-loading="isLoading"
      :sortable-fields="$options.sortableFields"
      @fetch-page="fetchPage"
    >
      <template #empty-state>
        <gl-empty-state
          :title="$options.i18n.emptyStateTitleLabel"
          :svg-path="emptyStateSvgPath"
          :svg-height="null"
          :description="$options.i18n.emptyStateDescriptionLabel"
          class="gl-py-8"
        >
          <template #actions>
            <gl-button
              v-gl-modal="$options.mlflowModalId"
              data-testid="empty-create-using-button"
              class="gl-mx-2 gl-mb-3 gl-mr-3"
            >
              {{ $options.i18n.createUsingMlflowLabel }}
            </gl-button>
          </template>
        </gl-empty-state>
      </template>
    </searchable-table>

    <gl-alert v-if="errorMessage" variant="warning" :dismissible="false">
      {{ errorMessage }}
    </gl-alert>
  </div>
</template>
