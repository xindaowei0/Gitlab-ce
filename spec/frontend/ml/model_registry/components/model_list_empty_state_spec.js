import { GlEmptyState } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import EmptyState from '~/ml/model_registry/components/model_list_empty_state.vue';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';

let wrapper;
const createWrapper = () => {
  wrapper = shallowMount(EmptyState, {
    provide: { mlflowTrackingUrl: 'path/to/mlflow', createModelPath: '/path/to/create' },
  });
};

const findEmptyState = () => wrapper.findComponent(GlEmptyState);
const findCopyButton = () => wrapper.findComponent(ClipboardButton);

const mlflowCmd = [
  'import os',
  'from mlflow import MlflowClient',
  '',
  'os.environ["MLFLOW_TRACKING_URI"] = "path/to/mlflow"',
  'os.environ["MLFLOW_TRACKING_TOKEN"] = <your_gitlab_token>',
  '',
  'client = MlflowClient()',
  "model_name = '<your_model_name>'",
  "description = 'Model description'",
  'model = client.create_registered_model(model_name, description=description)',
].join('\n');

describe('ml/model_registry/components/model_list_empty_state.vue', () => {
  beforeEach(() => {
    createWrapper();
  });

  describe('when entity type is model', () => {
    it('shows the correct empty state', () => {
      expect(findEmptyState().props()).toMatchObject({
        title: 'No models registered',
        primaryButtonText: 'Import model',
        primaryButtonLink: '/path/to/create',
        secondaryButtonText: 'MLflow compatibility',
        secondaryButtonLink:
          '/help/user/project/ml/model_registry/index#creating-machine-learning-models-and-model-versions',
        svgPath: 'file-mock',
      });

      expect(findEmptyState().text()).toContain(
        'Import your machine learning using GitLab directly or using the MLflow client:',
      );
      expect(findEmptyState().text()).toContain(mlflowCmd);
    });

    it('creates the copy text button', () => {
      expect(findCopyButton().props('text')).toBe(mlflowCmd);
    });
  });
});
