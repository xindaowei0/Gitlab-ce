<script>
import { GlEmptyState, GlPagination, GlLoadingIcon } from '@gitlab/ui';
import EMPTY_STATE_SVG_URL from '@gitlab/svgs/dist/illustrations/empty-state/empty-activity-md.svg?url';
import { __, s__ } from '~/locale';
import axios from '~/lib/utils/axios_utils';
import { createAlert } from '~/alert';
import ContributionEvents from '~/contribution_events/components/contribution_events.vue';

const PAGE_SIZE = 20;

export default {
  name: 'OrganizationsActivityApp',
  i18n: {
    emptyStateTitle: __('No activities found'),
    eventsErrorMessage: s__(
      'Organization|An error occurred loading the activity. Please refresh the page to try again.',
    ),
  },
  components: {
    ContributionEvents,
    GlEmptyState,
    GlPagination,
    GlLoadingIcon,
  },
  props: {
    organizationActivityPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      events: [],
      eventsLoading: false,
      page: 1,
      hasNextPage: false,
    };
  },
  computed: {
    showEmptyState() {
      return !this.eventsLoading && !this.events.length;
    },
    nextPage() {
      // next-page prop expects number or undefined
      return this.hasNextPage ? this.page + 1 : undefined;
    },
    prevPage() {
      return this.page - 1;
    },
    offset() {
      // Offset is starts at 0, but pages start at page 1.  We need to use -1 logic to generate offset
      return (this.page - 1) * PAGE_SIZE;
    },
  },
  async mounted() {
    this.fetchEvents();
  },
  methods: {
    async fetchEvents(page = 1) {
      this.eventsLoading = true;
      this.page = page;

      try {
        const {
          data: { events, has_next_page: hasNextPage },
        } = await axios.get(this.organizationActivityPath, {
          params: { offset: this.offset },
        });

        this.hasNextPage = hasNextPage;
        this.events = events;
      } catch (error) {
        createAlert({ message: this.$options.i18n.eventsErrorMessage, error, captureError: true });
      } finally {
        this.eventsLoading = false;
      }
    },
  },
  EMPTY_STATE_SVG_URL,
};
</script>

<template>
  <div v-if="!showEmptyState">
    <contribution-events :events="events" />
    <gl-loading-icon v-if="eventsLoading" size="md" class="gl-mb-3" />
    <gl-pagination
      :value="page"
      :prev-page="prevPage"
      :next-page="nextPage"
      :disabled="eventsLoading"
      align="center"
      class="gl-w-full"
      @input="fetchEvents"
    />
  </div>
  <gl-empty-state
    v-else-if="showEmptyState"
    :title="$options.i18n.emptyStateTitle"
    :svg-path="$options.EMPTY_STATE_SVG_URL"
  />
</template>
