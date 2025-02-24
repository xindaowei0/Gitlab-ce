import { shallowMount } from '@vue/test-utils';
import VueApollo from 'vue-apollo';
import Vue from 'vue';
import { fetchPolicies } from '~/lib/graphql';
import createMockApollo from 'helpers/mock_apollo_helper';
import ciConfigVariablesQuery from '~/ci/pipeline_new/graphql/queries/ci_config_variables.graphql';
import PipelineVariablesForm from '~/ci/pipeline_new/components/pipeline_variables_form.vue';
import waitForPromises from 'helpers/wait_for_promises';

Vue.use(VueApollo);

describe('PipelineVariablesForm', () => {
  let wrapper;
  let mockApollo;
  let mockCiConfigVariables;

  const defaultProps = {
    projectPath: 'group/project',
    defaultBranch: 'main',
    refParam: '',
  };

  const createComponent = async (props = {}, waitForApollo = true) => {
    const handlers = [[ciConfigVariablesQuery, mockCiConfigVariables]];
    mockApollo = createMockApollo(handlers);

    wrapper = shallowMount(PipelineVariablesForm, {
      apolloProvider: mockApollo,
      propsData: { ...defaultProps, ...props },
    });

    if (waitForApollo) {
      await waitForPromises();
    }
  };

  beforeEach(() => {
    mockCiConfigVariables = jest.fn().mockResolvedValue({
      data: {
        project: {
          ciConfigVariables: [],
        },
      },
    });
  });

  describe('loading states', () => {
    it('is loading when query is in flight', async () => {
      mockCiConfigVariables.mockImplementation(() => new Promise(() => {}));
      await createComponent(defaultProps, false);

      expect(wrapper.vm.isLoading).toBe(true);
    });

    it('is not loading after query completes', async () => {
      await createComponent();

      expect(wrapper.vm.isLoading).toBe(false);
    });
  });

  describe('query configuration', () => {
    it('has correct apollo query configuration', async () => {
      await createComponent();
      const { apollo } = wrapper.vm.$options;

      expect(apollo.ciConfigVariables).toMatchObject({
        fetchPolicy: fetchPolicies.NO_CACHE,
        pollInterval: 2000,
        query: ciConfigVariablesQuery,
      });
    });

    it('makes query with correct variables', async () => {
      await createComponent({
        projectPath: 'group/project',
        refParam: 'feature',
      });

      const { variables } = wrapper.vm.$options.apollo.ciConfigVariables;
      const result = variables.call(wrapper.vm);

      expect(result).toEqual({
        fullPath: 'group/project',
        ref: 'feature',
      });
    });

    it('handles empty project response', async () => {
      await createComponent();
      const { update } = wrapper.vm.$options.apollo.ciConfigVariables;

      expect(update({ project: null })).toEqual([]);
    });
  });
});
