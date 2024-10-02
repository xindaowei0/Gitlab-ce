<script>
import { GlLink, GlLoadingIcon } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { createAlert } from '~/alert';
import { s__ } from '~/locale';
import ProjectsList from '~/vue_shared/components/projects_list/projects_list.vue';
import ContributionEvents from '~/contribution_events/components/contribution_events.vue';
import { getUserProjects } from '~/rest_api';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';
import { VISIBILITY_LEVEL_PUBLIC_STRING } from '~/visibility_level/constants';
import ActivityCalendar from '../activity_calendar.vue';

export default {
  name: 'RouterViewOverview',
  i18n: {
    personalProjects: s__('UserProfile|Personal projects'),
    activity: s__('UserProfile|Activity'),
    viewAll: s__('UserProfile|View all'),
    eventsErrorMessage: s__(
      'UserProfile|An error occurred loading the activity. Please refresh the page to try again.',
    ),
    personalProjectsErrorMessage: s__(
      'UserProfile|An error occurred loading the personal projects. Please refresh the page to try again.',
    ),
  },
  components: { GlLoadingIcon, GlLink, ActivityCalendar, ProjectsList, ContributionEvents },
  inject: ['userActivityPath', 'userId'],
  data() {
    return {
      events: [],
      eventsLoading: false,
      personalProjectsLoading: true,
      personalProjects: [],
    };
  },
  mounted() {
    this.fetchEvents();
    this.fetchPersonalProjects();
  },
  methods: {
    async fetchEvents() {
      this.eventsLoading = true;

      try {
        const { data: events } = await axios.get(this.userActivityPath, {
          params: { limit: 10 },
        });
        this.events = events;
      } catch (error) {
        createAlert({ message: this.$options.i18n.eventsErrorMessage, error, captureError: true });
      } finally {
        this.eventsLoading = false;
      }
    },
    async fetchPersonalProjects() {
      try {
        const response = await getUserProjects(this.userId, { per_page: 3 });
        this.personalProjects = convertObjectPropsToCamelCase(response.data, { deep: true }).map(
          (project) => {
            // This API does not return the `visibility` key if user is signed out.
            // Because this API only returns public projects when signed out, in this case, we can assume
            // the `visibility` attribute is `public` if it is missing.
            if (!project.visibility) {
              return {
                ...project,
                visibility: VISIBILITY_LEVEL_PUBLIC_STRING,
              };
            }

            return project;
          },
        );
        this.personalProjectsLoading = false;
      } catch (error) {
        createAlert({ message: this.$options.i18n.personalProjectsErrorMessage });
      }
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-wrap">
    <div class="gl-w-full" data-testid="activity-section">
      <div class="gl-flex gl-items-center gl-border-b-1 gl-border-b-gray-100 gl-border-b-solid">
        <h4 class="gl-grow">{{ $options.i18n.activity }}</h4>
        <gl-link href="">{{ $options.i18n.viewAll }}</gl-link>
      </div>
      <activity-calendar />
      <gl-loading-icon v-if="eventsLoading" class="gl-mt-5" size="md" />
      <contribution-events v-else :events="events" />
    </div>
    <div class="gl-w-full" data-testid="personal-projects-section">
      <div class="gl-flex gl-items-center gl-border-b-1 gl-border-b-gray-100 gl-border-b-solid">
        <h4 class="gl-grow">{{ $options.i18n.personalProjects }}</h4>
        <gl-link href="">{{ $options.i18n.viewAll }}</gl-link>
      </div>
      <gl-loading-icon v-if="personalProjectsLoading" class="gl-mt-5" size="md" />
      <projects-list v-else :projects="personalProjects" />
    </div>
  </div>
</template>
