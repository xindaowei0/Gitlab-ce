<script>
import { GlEmptyState } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'ExternalConfigEmptyState',
  components: {
    GlEmptyState,
  },
  i18n: {
    title: __("This project's pipeline configuration is located outside this repository"),
    description: __(
      'To edit the pipeline configuration, you must go to the project or external site that hosts the file.',
    ),
  },
  inject: {
    emptyStateIllustrationPath: {
      default: '',
    },
  },
};
</script>
<template>
  <gl-empty-state
    :title="$options.i18n.title"
    :description="$options.i18n.description"
    :svg-path="emptyStateIllustrationPath"
  />
</template>
