<script>
import { GlAlert, GlSprintf } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';

export default {
  name: 'InputsAdoptionBanner',
  components: { GlAlert, GlSprintf },
  inputsDocsPath: helpPagePath('ci/yaml/inputs'),
  inject: ['pipelineEditorPath'],
};
</script>

<template>
  <gl-alert
    variant="tip"
    class="gl-my-4"
    :primary-button-text="s__('Pipelines|Go to the pipeline editor')"
    :primary-button-link="pipelineEditorPath"
    :secondary-button-text="__('Learn more')"
    :secondary-button-link="$options.inputsDocsPath"
  >
    <gl-sprintf
      :message="
        s__(
          'Pipelines| Using %{codeStart}inputs%{codeEnd} to control pipeline behavior offers improved security and flexibility. Consider updating your pipelines to use %{codeStart}inputs%{codeEnd} instead.',
        )
      "
    >
      <template #code="{ content }">
        <code>{{ content }}</code>
      </template>
    </gl-sprintf>
  </gl-alert>
</template>
