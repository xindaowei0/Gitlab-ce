<script>
import ProjectAvatar from '~/vue_shared/components/project_avatar.vue';
import HomePanelHeading from './home_panel_heading.vue';

export default {
  components: {
    ProjectAvatar,
    HomePanelHeading,
  },
  inject: {
    projectAvatar: {
      default: '',
    },
    projectId: {
      default: '',
    },
    projectName: {
      default: '',
    },
  },
};
</script>

<template>
  <div class="home-panel-title-row gl-display-flex gl-align-items-center">
    <project-avatar
      :alt="projectName"
      :project-id="projectId"
      :project-name="projectName"
      :size="48"
      :project-avatar-url="projectAvatar"
      class="gl-align-self-start gl-flex-shrink-0 gl-mr-3"
    />

    <home-panel-heading />
  </div>
</template>
