<script>
import { GlIcon } from '@gitlab/ui';
import { n__ } from '~/locale';
import ProjectAvatar from '../project_avatar.vue';

export default {
  name: 'ImportHistoryTableRowDestination',
  components: {
    GlIcon,
    ProjectAvatar,
  },
  props: {
    destination: {
      type: Object,
      required: true,
    },
  },
  computed: {
    avatarProps() {
      return {
        projectName: this.destination.path,
        ...this.destination.avatarProps,
        size: 16,
      };
    },
    subGroups() {
      return n__('%d subgroup', '%d subgroups', this.destination.subgroups);
    },
    projects() {
      return n__('%d project', '%d projects', this.destination.projects);
    },
  },
};
</script>

<template>
  <div data-testid="import-history-table-row-destination" class="gl-flex gl-flex-col gl-gap-3">
    <div class="gl-flex gl-gap-3">
      <project-avatar v-bind="avatarProps" class="gl-self-center" />
      <span>
        {{ destination.path }}
      </span>
    </div>
    <div v-if="destination.subgroups" class="gl-flex gl-items-center gl-gap-3">
      <gl-icon name="group" /> {{ subGroups }}
    </div>
    <div v-if="destination.projects" class="gl-flex gl-items-center gl-gap-3">
      <gl-icon name="project" /> {{ projects }}
    </div>
  </div>
</template>
