<script>
import { GlButton, GlCard, GlLink, GlTooltipDirective } from '@gitlab/ui';
import { __, sprintf } from '~/locale';
import { visitUrl } from '~/lib/utils/url_utility';
import { RESOURCE_TYPES } from '~/groups_projects/constants';
import { archiveGroup } from '~/api/groups_api';
import { archiveProject } from '~/api/projects_api';

export default {
  name: 'ArchiveSettings',
  components: {
    GlCard,
    GlLink,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    resourceType: {
      type: String,
      required: true,
      validator: (value) => Object.values(RESOURCE_TYPES).includes(value),
    },
    resourceId: {
      type: String,
      required: true,
    },
    resourcePath: {
      type: String,
      required: true,
    },
    helpPath: {
      type: String,
      required: false,
      default: null,
    },
  },
  computed: {
    headerText() {
      return sprintf(__('Archive %{resourceType}'), { resourceType: this.resourceType });
    },
    bodyText() {
      return sprintf(
        __(
          'Make your %{resourceType} read-only while preserving all data and access to its repository, issues, and merge requests.',
        ),
        { resourceType: this.resourceType },
      );
    },
    helpLinkText() {
      return sprintf(__('How do I archive a %{resourceType}?'), {
        resourceType: this.resourceType,
      });
    },
  },
  methods: {
    // This is just a placeholder. We will extract this into a confirmation modal in the next steps.
    async archive() {
      const archiveResource =
        this.resourceType === RESOURCE_TYPES.GROUP ? archiveGroup : archiveProject;
      await archiveResource(this.resourceId);
      visitUrl(this.resourcePath);
    },
  },
};
</script>

<template>
  <gl-card>
    <template #header>
      <h4 class="gl-m-0 gl-text-base">{{ headerText }}</h4>
    </template>
    <template #default>
      <p>
        {{ bodyText }}
        <gl-link v-if="helpPath" :href="helpPath" target="_blank">
          {{ helpLinkText }}
        </gl-link>
      </p>
      <gl-button @click="archive">
        {{ __('Archive') }}
      </gl-button>
    </template>
  </gl-card>
</template>
