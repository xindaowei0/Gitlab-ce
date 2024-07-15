<script>
import VisibilityIcon from '~/vue_shared/components/visibility_icon.vue';
import CiCatalogueBadge from './ci_catalogue_badge.vue';
import ProjectArchivedBadge from './project_archived_badge.vue';

export default {
  components: {
    CiCatalogueBadge,
    ProjectArchivedBadge,
    VisibilityIcon,
  },
  inject: {
    cicdCatalogPath: {
      default: '',
    },
    isProjectArchived: {
      default: false,
    },
    projectName: {
      default: '',
    },
    projectVisibilityLevel: {
      default: '',
    },
  },
};
</script>

<template>
  <h1
    itemprop="name"
    data-testid="project-name-content"
    class="home-panel-title gl-heading-1 gl-flex gl-items-center gl-flex-wrap gl-gap-3 gl-break-anywhere gl-mb-0"
  >
    {{ projectName }}

    <visibility-icon :visibility-level="projectVisibilityLevel" />

    <ci-catalogue-badge v-if="cicdCatalogPath" :cicd-catalog-path="cicdCatalogPath" />

    <slot name="marked-for-deletion-badge"></slot>

    <project-archived-badge v-if="isProjectArchived" />
  </h1>
</template>
