<script>
import { GlModal } from '@gitlab/ui';
import { s__ } from '~/locale';
import { visitUrl } from '~/lib/utils/url_utility';
import { CREATE_EXPERIMENT_HELP_PATH, MLFLOW_USAGE_MODAL_ID } from '../constants';

export default {
  components: {
    GlModal,
  },
  inject: ['mlflowTrackingUrl'],
  computed: {
    instructions() {
      return [
        {
          label: s__('MlExperimentTracking|Setting up the environment'),
          cmd: [
            // eslint-disable-next-line @gitlab/require-i18n-strings
            'import os',
            '',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            'import mlflow',
            '',
            `os.environ["MLFLOW_TRACKING_URI"] = "${this.mlflowTrackingUrl}"`,
            'os.environ["MLFLOW_TRACKING_TOKEN"] = <your_gitlab_token>',
          ].join('\n'),
        },

        {
          label: s__('MlExperimentTracking|Creating an experiment'),
          cmd: [
            'mlflow.set_experiment("<your_experiment_name>")',
            '',
            'with mlflow.start_run():',
            '',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            '    # Associate the experiment to a CI/CD job',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            "    if os.getenv('GITLAB_CI'):",
            "        mlflow.set_tag('gitlab.CI_JOB_ID', os.getenv('CI_JOB_ID'))",
            '',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            '    # Your training code',
            '',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            '    # Log the hyperparameters',
            '    mlflow.log_param(key=<your_param>, value=<param_value>)',
            '',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            '    # Log the metrics',
            '    mlflow.log_metric(key=<your_metric>, value=<metric_value>)',
            '',
            // eslint-disable-next-line @gitlab/require-i18n-strings
            '    # Log the artifacts',
            '    mlflow.log_artifact(local_path=<your_model_artifacts>)',
          ].join('\n'),
        },
      ];
    },
  },
  methods: {
    openDocs() {
      visitUrl(CREATE_EXPERIMENT_HELP_PATH, true);
    },
  },
  modal: {
    title: s__('MlExperimentTracking|Using the MLflow client'),
    id: MLFLOW_USAGE_MODAL_ID,
    firstLine: s__(
      'MlExperimentTracking|Creating experiments with parameters, metrics, and artifacts, MLflow client:',
    ),
    actionPrimary: {
      text: s__('MlExperimentTracking|MLflow compatibility documentation'),
      attributes: {
        variant: 'confirm',
      },
    },
  },
};
</script>

<template>
  <gl-modal
    :modal-id="$options.modal.id"
    :title="$options.modal.title"
    :action-primary="$options.modal.actionPrimary"
    @primary="openDocs"
  >
    <p>{{ $options.modal.firstLine }}</p>

    <template v-for="instruction in instructions">
      <div :key="instruction.label">
        <label> {{ instruction.label }}</label>

        <pre
          class="code highlight gl-flex gl-border-none gl-p-2 gl-text-left gl-font-monospace"
          data-testid="preview-code"
        >
          <code class="gl-grow">{{ instruction.cmd }}</code>
        </pre>
      </div>
    </template>
  </gl-modal>
</template>
