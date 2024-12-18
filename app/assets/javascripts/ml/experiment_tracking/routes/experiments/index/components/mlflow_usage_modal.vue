<script>
import { GlLink, GlModal, GlSprintf, GlButton, GlTooltipDirective } from '@gitlab/ui';
import { s__ } from '~/locale';
import { CREATE_EXPERIMENT_HELP_PATH, MLFLOW_USAGE_MODAL_ID } from '../constants';

export default {
  components: {
    GlModal,
    GlSprintf,
    GlLink,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: ['mlflowTrackingUrl'],
  computed: {
    instruction() {
      return {
        label: s__('MlExperimentTracking|Creating an experiment'),
        cmd: [
          // eslint-disable-next-line @gitlab/require-i18n-strings
          'import os',
          'from mlflow import MlflowClient',
          '',
          `os.environ["MLFLOW_TRACKING_URI"] = "${this.mlflowTrackingUrl}"`,
          'os.environ["MLFLOW_TRACKING_TOKEN"] = <your_gitlab_token>',
          '',
          'client = MlflowClient()',
          '',
          `client.create_experiment(name="<your_experiment_name>", tags={'key': 'value'})`,
        ].join('\n'),
      };
    },
  },
  MLFLOW_USAGE_MODAL_ID,
  CREATE_EXPERIMENT_HELP_PATH,
};
</script>

<template>
  <gl-modal
    :modal-id="$options.MLFLOW_USAGE_MODAL_ID"
    :title="s__('MlExperimentTracking|Using the MLflow client')"
    hide-footer
    no-focus-on-show
  >
    <p>{{ s__('MlExperimentTracking|Creating experiments using the MLflow client:') }}</p>

    <div :key="instruction.label">
      <label> {{ instruction.label }}</label>

      <pre
        class="code highlight gl-flex gl-border-none gl-p-2 gl-text-left gl-font-monospace"
        data-testid="preview-code"
      >
        <code class="gl-grow">{{ instruction.cmd }}</code>
        <gl-button
          v-gl-tooltip
          category="tertiary"
          icon="copy-to-clipboard"
          class="-gl-my-2 gl-ml-2"
          size="small"
          :title="__('Copy instructions')"
          :data-clipboard-text="instruction.cmd"
          :aria-label="__('Copy to clipboard')"
          data-testid="copy-code-block-btn"
        />
      </pre>
    </div>

    <p>
      <gl-sprintf
        :message="
          s__(
            'MlExperimentTracking|To learn more about MLflow client compatibility, see %{linkStart}the documentation%{linkEnd}.',
          )
        "
      >
        <template #link="{ content }">
          <gl-link :href="$options.CREATE_EXPERIMENT_HELP_PATH" target="_blank">{{
            content
          }}</gl-link>
        </template>
      </gl-sprintf>
    </p>
  </gl-modal>
</template>
