<script>
import Icon from '~/vue_shared/components/icon.vue';
import { GlTooltipDirective, GlButton } from '@gitlab/ui';

export default {
  name: 'ResolveWithIssueButton',
  components: {
    Icon,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    link: {
      type: String,
      default: '',
    },
  },
};
</script>

<template>
  <div class="btn-group" role="group">
    <gl-button
      ref="link"
      v-gl-tooltip
      :href="link"
      :title="s__('MergeRequests|Resolve this discussion in a new issue')"
      class="new-issue-for-discussion discussion-create-issue-btn"
    >
      <icon name="issue-new" />
    </gl-button>
  </div>
</template>
