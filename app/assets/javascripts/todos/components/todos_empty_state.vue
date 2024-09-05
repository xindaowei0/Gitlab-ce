<script>
import { GlEmptyState } from '@gitlab/ui';
import emptyTodosSvgPath from '@gitlab/svgs/dist/illustrations/empty-todos-all-done-md.svg';
import { s__ } from '~/locale';
import { helpPagePath } from '~/helpers/help_page_helper';

export default {
  components: {
    GlEmptyState,
  },
  computed: {
    title() {
      // TODO: Choose one out of pool of options.
      return s__('Todos|Nothing left to do. High five!');
    },
    description() {
      // TODO: Add links to issues and MRs
      return s__(
        'Todos|Not sure where to go next? Take a look at your assigned issues or merge requests.',
      );
    },
  },
  emptyTodosSvgPath,
  docsPath: helpPagePath('user/todos', { anchor: 'actions-that-create-to-do-items' }),
};
</script>

<template>
  <gl-empty-state :title="title" :svg-path="$options.emptyTodosSvgPath">
    <template #description>
      <p>{{ description }}</p>
      <p>
        <a :href="$options.docsPath" target="_blank">{{
          s__('Todos| What actions create to-do items?')
        }}</a>
      </p>
    </template>
  </gl-empty-state>
</template>
