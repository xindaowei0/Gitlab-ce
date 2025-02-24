import { shallowMount } from '@vue/test-utils';
import PipelineVariablesForm from '~/ci/pipeline_new/components/pipeline_variables_form.vue';

describe('PipelineVariablesForm', () => {
  let wrapper;

  const defaultProps = {
    projectPath: 'group/project',
    defaultBranch: 'main',
    refParam: '',
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMount(PipelineVariablesForm, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  describe('ref handling', () => {
    it('sets fullName for default branch', () => {
      createComponent({
        refParam: 'main',
        defaultBranch: 'main',
      });

      expect(wrapper.vm.refValue.fullName).toBe('refs/heads/main');
    });

    it('does not set fullName for non-default branch', () => {
      createComponent({
        refParam: 'feature',
        defaultBranch: 'main',
      });

      expect(wrapper.vm.refValue.fullName).toBeUndefined();
    });

    it('computes refQueryParam correctly with fullName', () => {
      createComponent({
        refParam: 'main',
        defaultBranch: 'main',
      });

      expect(wrapper.vm.refQueryParam).toBe('refs/heads/main');
    });

    it('computes refQueryParam correctly with shortName', () => {
      createComponent({
        refParam: 'feature',
        defaultBranch: 'main',
      });

      expect(wrapper.vm.refQueryParam).toBe('feature');
    });
  });

  describe('GraphQL configuration', () => {
    it('has correct apollo query configuration', () => {
      createComponent();
      const { apollo } = wrapper.vm.$options;

      expect(apollo.ciConfigVariables).toMatchObject({
        fetchPolicy: 'no-cache',
        pollInterval: 2000,
      });
    });

    it('constructs correct variables for GraphQL query', () => {
      createComponent({
        projectPath: 'group/project',
        refParam: 'feature',
      });

      const variablesFunc = wrapper.vm.$options.apollo.ciConfigVariables.variables;
      const variables = variablesFunc.bind(wrapper.vm)();

      expect(variables).toEqual({
        fullPath: 'group/project',
        ref: 'feature',
      });
    });

    it('handles empty project response', () => {
      createComponent();
      const { update } = wrapper.vm.$options.apollo.ciConfigVariables;

      expect(update({ project: null })).toEqual([]);
    });
  });
});
