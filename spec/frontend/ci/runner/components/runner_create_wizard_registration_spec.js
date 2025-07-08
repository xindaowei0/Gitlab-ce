import Vue from 'vue';
import VueApollo from 'vue-apollo';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import RunnerCreateWizardRegistration from '~/ci/runner/components/runner_create_wizard_registration.vue';

Vue.use(VueApollo);

describe('Create New Runner Registration', () => {
  let wrapper;

  const createComponent = ({ props = {}, handlers = [] } = {}) => {
    wrapper = shallowMountExtended(RunnerCreateWizardRegistration, {
      apolloProvider: createMockApollo(handlers),
      propsData: {
        currentStep: 3,
        stepsTotal: 3,
        runnerId: 'gid://gitlab/Ci::Runner/1',
        runnersPath: '/admin/runners',
        ...props,
      },
      data() {
        return { token: 'mock-registration-token' };
      },
    });

    return waitForPromises();
  };

  beforeEach(() => {
    createComponent();
  });

  const findMultiStepFormTemplate = () => wrapper.findComponent(MultiStepFormTemplate);
  const findToken = () => wrapper.findByTestId('token-input');
  const findCopyTokenButton = () => wrapper.findByTestId('copy-token-to-clipboard');
  const findLoadingIcon = () => wrapper.findByTestId('loading-icon-wrapper');

  describe('form', () => {
    it('passes the correct props to MultiStepFormTemplate', () => {
      expect(findMultiStepFormTemplate().props()).toMatchObject({
        title: 'Register your new runner',
        currentStep: 3,
        stepsTotal: 3,
      });
    });

    it('renders runner token', async () => {
      await waitForPromises();

      expect(findToken().exists()).toBe(true);
      expect(findToken().props('value')).toBe('mock-registration-token');
    });

    it('renders copy token to clipboard button', async () => {
      await waitForPromises();

      expect(findCopyTokenButton().exists()).toBe(true);
      expect(findCopyTokenButton().props('text')).toBe('mock-registration-token');
    });
  });

  describe('loading state', () => {
    it('shows the loading icon when data is not yet available', () => {
      createComponent();
      expect(findLoadingIcon().exists()).toBe(true);
    });

    it('removes the loading icon when data is available', async () => {
      await createComponent();
      expect(findLoadingIcon().exists()).toBe(false);
    });
  });
});
