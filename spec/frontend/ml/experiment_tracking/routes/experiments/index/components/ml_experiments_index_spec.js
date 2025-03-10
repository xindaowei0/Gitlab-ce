import { GlAlert, GlEmptyState } from '@gitlab/ui';
import Vue from 'vue';
import VueApollo from 'vue-apollo';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import MlExperimentsIndexApp from '~/ml/experiment_tracking/routes/experiments/index';
import ModelExperimentsHeader from '~/ml/experiment_tracking/components/model_experiments_header.vue';
import ExperimentsTable from '~/ml/experiment_tracking/components/experiments_table.vue';
import SearchableTable from '~/ml/model_registry/components/searchable_table.vue';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import { MLFLOW_USAGE_MODAL_ID } from '~/ml/experiment_tracking/routes/experiments/index/constants';
import { createMockDirective, getBinding } from 'helpers/vue_mock_directive';
import getExperimentsQuery from '~/ml/experiment_tracking/graphql/queries/get_experiments.query.graphql';
import {
  firstExperiment,
  secondExperiment,
  MockExperimentsQueryResult,
  MockExperimentsEmptyQueryResult,
} from './mock_data';

Vue.use(VueApollo);

describe('MlExperimentsIndex', () => {
  let wrapper;
  let apolloProvider;

  const createWrapper = async ({
    resolver = jest.fn().mockResolvedValue(MockExperimentsQueryResult),
  } = {}) => {
    const requestHandlers = [[getExperimentsQuery, resolver]];
    apolloProvider = createMockApollo(requestHandlers);

    wrapper = mountExtended(MlExperimentsIndexApp, {
      apolloProvider,
      directives: { GlModal: createMockDirective('gl-modal') },
      propsData: {
        projectPath: 'group/project',
        emptyStateSvgPath: 'path',
        mlflowTrackingUrl: 'mlflow/tracking/url',
      },
    });

    await waitForPromises();
  };

  beforeEach(() => {
    jest.spyOn(Sentry, 'captureException').mockImplementation();
  });

  const findAlert = () => wrapper.findComponent(GlAlert);
  const findEmptyState = () => wrapper.findComponent(GlEmptyState);
  const findSearchableTable = () => wrapper.findComponent(SearchableTable);
  const findTitleHeader = () => wrapper.findComponent(ModelExperimentsHeader);
  const findDocsButton = () => wrapper.findByTestId('empty-create-using-button');

  describe('empty state', () => {
    const resolver = jest.fn().mockResolvedValue(MockExperimentsEmptyQueryResult);
    beforeEach(() => createWrapper({ resolver }));

    it('displays empty state when no experiment', () => {
      expect(findEmptyState().exists()).toBe(true);
    });

    it('renders header', () => {
      expect(findTitleHeader().exists()).toBe(true);
    });

    it('creates button to docs', () => {
      expect(findDocsButton().text()).toBe('Create an experiment using MLflow');
      expect(getBinding(findDocsButton().element, 'gl-modal').value).toBe(MLFLOW_USAGE_MODAL_ID);
    });
  });

  describe('Title header', () => {
    beforeEach(() => createWrapper());

    it('has the right title', () => {
      expect(findTitleHeader().props('pageTitle')).toBe('Model experiments');
    });
  });

  describe('experiments table', () => {
    beforeEach(async () => {
      await createWrapper();
      findSearchableTable().vm.$emit('fetch-page', {});
      await waitForPromises();
    });

    it('displays the searchable table', () => {
      expect(findSearchableTable().exists()).toBe(true);
    });

    it('passes the correct props to the SearchableTable', () => {
      const tableProps = findSearchableTable().props();
      expect(tableProps.table).toBe(ExperimentsTable);
      expect(tableProps.showSearch).toBe(true);
      expect(tableProps.isLoading).toBe(false);
      expect(tableProps.items.length).toBe(2);

      // Check that the formatted items are passed correctly
      const formattedItems = tableProps.items;
      expect(formattedItems[0].nameColumn.name).toBe(firstExperiment.name);
      expect(formattedItems[0].nameColumn.path).toBe(firstExperiment.path);
      expect(formattedItems[0].candidateCountColumn).toBe(firstExperiment.candidateCount);

      expect(formattedItems[1].nameColumn.name).toBe(secondExperiment.name);
      expect(formattedItems[1].nameColumn.path).toBe(secondExperiment.path);
      expect(formattedItems[1].candidateCountColumn).toBe(secondExperiment.candidateCount);
    });
  });

  describe('data fetching', () => {
    beforeEach(async () => {
      await createWrapper();
    });

    it('passes the correct query variables when fetchPage is called', () => {
      const fetchSpy = jest.spyOn(wrapper.vm.$apollo.queries.experiments, 'fetchMore');

      findSearchableTable().vm.$emit('fetch-page', {
        orderBy: 'created_at',
        sort: 'desc',
      });

      expect(wrapper.vm.queryVariables).toEqual({
        fullPath: 'group/project',
        first: 20,
        orderBy: 'CREATED_AT',
        sort: 'DESC',
      });

      expect(fetchSpy).toHaveBeenCalled();
    });

    it('handles uppercase conversion for GraphQL enum values', () => {
      findSearchableTable().vm.$emit('fetch-page', {
        orderBy: 'updated_at',
        sort: 'asc',
      });

      expect(wrapper.vm.queryVariables).toEqual({
        fullPath: 'group/project',
        first: 20,
        orderBy: 'UPDATED_AT',
        sort: 'ASC',
      });
    });
  });

  describe('when loading data fails', () => {
    beforeEach(async () => {
      const error = new Error('Failure!');
      await createWrapper({ resolver: jest.fn().mockRejectedValue(error) });
    });

    it('error message is displayed', () => {
      expect(findAlert().text()).toContain('Failed to load experiments with error: Failure!');
    });

    it('error is logged in sentry', () => {
      expect(Sentry.captureException).toHaveBeenCalled();
    });
  });
});
