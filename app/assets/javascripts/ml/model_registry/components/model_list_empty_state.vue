<script>
import { GlEmptyState } from '@gitlab/ui';
import emptySvgUrl from '@gitlab/svgs/dist/illustrations/empty-state/empty-dag-md.svg?url';
import { helpPagePath } from '~/helpers/help_page_helper';
import { s__ } from '~/locale';
import ClipboardButton from '~/vue_shared/components/clipboard_button.vue';

export default {
  components: {
    GlEmptyState,
    ClipboardButton,
  },
  inject: ['mlflowTrackingUrl', 'createModelPath'],
  title: s__('MlModelRegistry|No models registered'),
  description: s__(
    'MlModelRegistry|Import your machine learning using GitLab directly or using the MLflow client:',
  ),
  createNew: s__('MlModelRegistry|Import model'),
  mlflowDocs: s__('MlModelRegistry|MLflow compatibility'),
  helpPath: helpPagePath('user/project/ml/model_registry/index', {
    anchor: 'creating-machine-learning-models-and-model-versions',
  }),
  emptySvgPath: emptySvgUrl,
  computed: {
    mlflowCommand() {
      return [
        // eslint-disable-next-line @gitlab/require-i18n-strings
        'import os',
        'from mlflow import MlflowClient',
        '',
        `os.environ["MLFLOW_TRACKING_URI"] = "${this.mlflowTrackingUrl}"`,
        'os.environ["MLFLOW_TRACKING_TOKEN"] = <your_gitlab_token>',
        '',
        'client = MlflowClient()',
        "model_name = '<your_model_name>'",
        // eslint-disable-next-line @gitlab/require-i18n-strings
        "description = 'Model description'",
        'model = client.create_registered_model(model_name, description=description)',
      ].join('\n');
    },
  },
};
</script>

<template>
  <gl-empty-state
    :title="$options.title"
    :primary-button-text="$options.createNew"
    :primary-button-link="createModelPath"
    :secondary-button-text="$options.mlflowDocs"
    :secondary-button-link="$options.helpPath"
    :svg-path="$options.emptySvgPath"
    :svg-height="null"
    class="gl-py-8"
  >
    <template #description>
      <p>{{ $options.description }}</p>
      <pre
        class="code highlight gl-flex gl-border-none gl-text-left gl-p-2"
        data-testid="preview-code"
      >
        <code>{{ mlflowCommand }}</code>
        <clipboard-button
          category="tertiary"
          :text="mlflowCommand"
          class="gl-self-start"
          :title="__('Copy')"
        />
      </pre>
    </template>
  </gl-empty-state>
</template>
