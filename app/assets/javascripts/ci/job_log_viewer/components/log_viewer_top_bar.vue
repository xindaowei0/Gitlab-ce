<script>
import { GlLink, GlExperimentBadge } from '@gitlab/ui';

export default {
  name: 'LogViewerTopBar',
  components: {
    GlLink,
    GlExperimentBadge,
  },
  props: {
    hasJobLogTimestampsEnabled: {
      type: Boolean,
      default: () => false,
      required: false,
    },
  },
};
</script>
<template>
  <div class="job-log-viewer-top-bar gl-flex gl-items-center gl-justify-between">
    <div>
      {{ s__('Job|Full log viewer') }}
      <gl-experiment-badge />
      <span v-if="hasJobLogTimestampsEnabled">
        {{ s__('Job|Log timestamps in UTC.') }}
      </span>
    </div>
    <div>
      <gl-link href="https://gitlab.com/gitlab-org/gitlab/-/issues/454817" target="_blank">{{
        s__('Job|Give feedback')
      }}</gl-link>
    </div>
  </div>
</template>
