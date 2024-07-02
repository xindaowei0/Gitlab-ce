<script>
import { GlEmptyState } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  i18n: {
    title: __('Sorry, your filter produced no results'),
    description: __('To widen your search, change or remove filters above.'),
  },
  components: {
    GlEmptyState,
  },
  inject: {
    pipelineEditorPath: {
      default: '',
    },
    emptyStateSvgPath: {
      default: '',
    },
  },
};
</script>

<template>
  <gl-empty-state
    :title="$options.i18n.title"
    :description="$options.i18n.description"
    :svg-path="emptyStateSvgPath"
    data-testid="jobs-empty-search-state"
  />
</template>
