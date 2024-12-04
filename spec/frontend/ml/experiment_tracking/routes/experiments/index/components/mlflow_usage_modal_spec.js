import { shallowMount } from '@vue/test-utils';
import { GlModal } from '@gitlab/ui';
import MlflowUsageModal from '~/ml/experiment_tracking/routes/experiments/index/components/mlflow_usage_modal.vue';
import { MLFLOW_USAGE_MODAL_ID } from '~/ml/experiment_tracking/routes/experiments/index/constants';

let wrapper;
const createWrapper = () => {
  wrapper = shallowMount(MlflowUsageModal, {
    provide: { mlflowTrackingUrl: 'path/to/mlflow' },
  });
};

const findModal = () => wrapper.findComponent(GlModal);

describe('ml/experiment_tracking/routes/experiments/index/components/mlflow_usage_modal.vue', () => {
  beforeEach(() => {
    createWrapper();
  });

  it('renders the modal with correct props', () => {
    expect(findModal().props()).toMatchObject({
      title: 'Using the MLflow client',
      modalId: MLFLOW_USAGE_MODAL_ID,
      actionPrimary: {
        text: 'MLflow compatibility documentation',
        attributes: {
          variant: 'confirm',
        },
      },
    });
  });

  it('renders the text', () => {
    const text = findModal().text();
    const expectedLines = [
      'Creating experiments with parameters, metrics, and artifacts, MLflow client:',
      'Setting up the environment',
      'import os',
      'import mlflow',
      'os.environ["MLFLOW_TRACKING_URI"] = "path/to/mlflow"',
      'os.environ["MLFLOW_TRACKING_TOKEN"] = <your_gitlab_token>',
      'Creating an experiment',
      'mlflow.set_experiment("<your_experiment_name>")',
      'with mlflow.start_run():',
      '    # Associate the experiment to a CI/CD job',
      "    if os.getenv('GITLAB_CI')",
      "        mlflow.set_tag('gitlab.CI_JOB_ID', os.getenv('CI_JOB_ID'))",
      '    # Your training code',
      '    # Log the hyperparameters',
      '    mlflow.log_param(key=<your_param>, value=<param_value>)',
      '    # Log the metrics',
      '    mlflow.log_metric(key=<your_metric>, value=<metric_value>)',
      '    # Log the artifacts',
      '    mlflow.log_artifact(local_path=<your_model_artifacts>)',
    ];

    expectedLines.forEach((line) => expect(text).toContain(line));
  });
});
