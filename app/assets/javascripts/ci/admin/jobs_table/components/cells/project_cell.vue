<script>
import { GlLink } from '@gitlab/ui';

export default {
  components: {
    GlLink,
  },
  props: {
    job: {
      type: Object,
      required: true,
    },
  },
  computed: {
    project() {
      return this.job.pipeline?.project;
    },
    projectName() {
      return this.project?.fullPath;
    },
    projectUrl() {
      return this.project?.webUrl;
    },
    canReadProject() {
      return this.project?.userPermissions?.readProject;
    },
  },
};
</script>
<template>
  <div class="gl-truncate">
    <gl-link v-if="canReadProject" :href="projectUrl" data-testid="job-project-link">{{
      projectName
    }}</gl-link>
    <span v-else>{{ projectName }}</span>
  </div>
</template>
