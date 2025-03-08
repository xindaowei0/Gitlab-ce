<script>
import { GlBadge, GlIcon } from '@gitlab/ui';
import { getTimeago } from '~/lib/utils/datetime/timeago_utility';

export default {
  name: 'MergeRequestListItem',
  components: {
    GlBadge,
    GlIcon,
  },
  props: {
    mergeRequest: {
      type: Object,
      required: true,
    },
    showBorder: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    formattedTime() {
      return getTimeago().format(this.mergeRequest.createdAt);
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-col gl-gap-1 gl-p-2" :class="{ 'gl-border-b': !showBorder }">
    <div class="gl-flex gl-items-center gl-justify-between">
      <div class="gl-inline-flex gl-items-center gl-gap-2">
        <gl-badge class="gl-mr-2" variant="success">
          <gl-icon name="merge-request" />
          {{ __('Open') }}
        </gl-badge>
        <span class="gl-text-subtle"> {{ __('Opened') }} <time v-text="formattedTime"></time></span>
      </div>
    </div>
    <h5 class="my-2">{{ mergeRequest.title }}</h5>
    <!-- eslint-disable @gitlab/vue-require-i18n-strings -->
    <div class="gl-flex gl-flex-col gl-gap-1 gl-text-subtle" data-testid="project-info">
      <div class="gl-flex gl-gap-1">
        <gl-icon name="project" />{{ `${mergeRequest.project.fullPath} !${mergeRequest.iid}` }}
      </div>
      <div
        v-for="assignee in mergeRequest.assignees.nodes"
        :key="assignee.id"
        class="gl-flex gl-gap-1"
        data-testid="assignee-info"
      >
        <gl-icon name="user" />{{ `${assignee.name}` }}
      </div>
      <div class="gl-flex gl-gap-1" data-testid="source-branch-info">
        <gl-icon name="branch" />{{ `${mergeRequest.sourceBranch}` }}
      </div>
    </div>
    <!-- eslint-enable @gitlab/vue-require-i18n-strings -->
  </div>
</template>
