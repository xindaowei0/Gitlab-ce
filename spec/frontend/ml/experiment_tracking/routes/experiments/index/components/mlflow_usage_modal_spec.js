import { shallowMount } from '@vue/test-utils';
import { GlModal, GlButton } from '@gitlab/ui';
import MlflowUsageModal from '~/ml/experiment_tracking/routes/experiments/index/components/mlflow_usage_modal.vue';
import { MLFLOW_USAGE_MODAL_ID } from '~/ml/experiment_tracking/routes/experiments/index/constants';

let wrapper;
const createWrapper = () => {
  wrapper = shallowMount(MlflowUsageModal, {
    provide: { mlflowTrackingUrl: 'path/to/mlflow' },
    computed: {
      instruction: () => ({
        label: 'Creating an experiment',
        cmd: 'import mlflow',
      }),
    },
  });
};

const findModal = () => wrapper.findComponent(GlModal);
const findCmd = () => findModal().find('code');
const findCopyButton = () => wrapper.findComponent(GlButton);

describe('ml/experiment_tracking/routes/experiments/index/components/mlflow_usage_modal.vue', () => {
  beforeEach(() => {
    createWrapper();
  });

  it('renders the modal with correct props', () => {
    expect(findModal().props()).toMatchObject({
      title: 'Using the MLflow client',
      modalId: MLFLOW_USAGE_MODAL_ID,
    });
  });

  it('renders the intro text', () => {
    expect(wrapper.text()).toMatch('Creating experiments using the MLflow client:');
  });

  it('renders the cmd', () => {
    expect(findCmd().text()).toBe('import mlflow');
  });

  describe('copy button', () => {
    it('copies the text of the code block', () => {
      expect(findCopyButton().attributes('data-clipboard-text')).toBe('import mlflow');
    });
  });
});
