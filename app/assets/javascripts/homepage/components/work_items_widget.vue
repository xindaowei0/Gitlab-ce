<script>
import { GlIcon, GlLink } from '@gitlab/ui';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import { InternalEvents } from '~/tracking';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { formatNumberWithScale } from '~/lib/utils/number_utils';
import workItemsWidgetMetadataQuery from '../graphql/queries/work_items_widget_metadata.query.graphql';
import {
  EVENT_USER_FOLLOWS_LINK_ON_HOMEPAGE,
  TRACKING_LABEL_ISSUES,
  TRACKING_PROPERTY_ASSIGNED_TO_YOU,
  TRACKING_PROPERTY_AUTHORED_BY_YOU,
} from '../tracking_constants';
import VisibilityChangeDetector from './visibility_change_detector.vue';

export default {
  name: 'WorkItemsWidget',
  components: {
    GlIcon,
    GlLink,
    VisibilityChangeDetector,
  },
  mixins: [timeagoMixin, InternalEvents.mixin()],
  props: {
    assignedToYouPath: {
      type: String,
      required: true,
    },
    authoredByYouPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      metadata: {},
      hasError: false,
    };
  },
  apollo: {
    metadata: {
      query: workItemsWidgetMetadataQuery,
      variables() {
        return { username: gon.current_username };
      },
      update({ currentUser }) {
        return currentUser;
      },
      error(error) {
        this.hasError = true;
        Sentry.captureException(error);
      },
    },
  },
  computed: {
    assignedCount() {
      const count = this.metadata?.assigned?.count;
      return count !== undefined ? this.formatCount(count) : '-';
    },
    assignedLastUpdatedAt() {
      return this.metadata?.assigned?.nodes?.[0]?.updatedAt ?? null;
    },
    authoredCount() {
      const count = this.metadata?.authored?.count;
      return count !== undefined ? this.formatCount(count) : '-';
    },
    authoredLastUpdatedAt() {
      return this.metadata?.authored?.nodes?.[0]?.updatedAt ?? null;
    },
  },
  methods: {
    formatCount(count) {
      return formatNumberWithScale(count);
    },
    reload() {
      this.hasError = false;
      this.$apollo.queries.metadata.refetch();
    },
    handleAssignedClick() {
      this.trackEvent(EVENT_USER_FOLLOWS_LINK_ON_HOMEPAGE, {
        label: TRACKING_LABEL_ISSUES,
        property: TRACKING_PROPERTY_ASSIGNED_TO_YOU,
      });
    },
    handleAuthoredClick() {
      this.trackEvent(EVENT_USER_FOLLOWS_LINK_ON_HOMEPAGE, {
        label: TRACKING_LABEL_ISSUES,
        property: TRACKING_PROPERTY_AUTHORED_BY_YOU,
      });
    },
  },
};
</script>

<template>
  <visibility-change-detector class="gl-flex gl-w-full" @visible="reload">
    <div class="gl-flex gl-w-full gl-gap-4">
      <gl-link
        class="gl-border gl-flex-1 gl-cursor-pointer gl-rounded-lg gl-border-subtle gl-bg-subtle gl-px-4 gl-py-4 hover:gl-bg-gray-10 dark:hover:gl-bg-alpha-light-8"
        :href="assignedToYouPath"
        :aria-label="`Assigned to you: ${assignedCount} work items`"
        variant="meta"
        @click="handleAssignedClick"
      >
        <div>
          <div v-if="hasError" class="gl-m-2">
            <p class="gl-mb-2 gl-text-red-500">{{ __('Error loading data') }}</p>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ s__('HomePageWorkItemsWidget|Issues assigned to you') }}
            </p>
          </div>
          <div v-else>
            <div class="gl-m-2 gl-flex gl-items-center gl-gap-4">
              <h1 class="gl-heading-1 gl-mb-0" data-testid="assigned-count">{{ assignedCount }}</h1>
              <gl-icon name="work-item-issue" :size="16" />
            </div>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ s__('HomePageWorkItemsWidget|Issues assigned to you') }}
            </p>
            <span
              v-if="assignedLastUpdatedAt"
              data-testid="assigned-last-updated-at"
              class="gl-text-sm gl-text-gray-400 gl-text-subtle"
            >
              {{ timeFormatted(assignedLastUpdatedAt) }}
            </span>
          </div>
        </div>
      </gl-link>
      <gl-link
        class="gl-border gl-flex-1 gl-cursor-pointer gl-rounded-lg gl-border-subtle gl-bg-subtle gl-p-5 hover:gl-bg-gray-10 dark:hover:gl-bg-alpha-light-8"
        :href="authoredByYouPath"
        :aria-label="`Authored by you: ${authoredCount} work items`"
        variant="meta"
        @click="handleAuthoredClick"
      >
        <div>
          <div v-if="hasError" class="gl-m-2">
            <p class="gl-mb-2 gl-text-red-500">{{ __('Error loading data') }}</p>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ s__('HomePageWorkItemsWidget|Issues authored by you') }}
            </p>
          </div>
          <div v-else>
            <div class="gl-m-2 gl-flex gl-items-center gl-gap-4">
              <h1 class="gl-heading-1 gl-mb-0" data-testid="authored-count">{{ authoredCount }}</h1>
              <gl-icon name="work-item-issue" :size="16" />
            </div>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ s__('HomePageWorkItemsWidget|Issues authored by you') }}
            </p>
            <span
              v-if="authoredLastUpdatedAt"
              data-testid="authored-last-updated-at"
              class="gl-text-sm gl-text-gray-400 gl-text-subtle"
            >
              {{ timeFormatted(authoredLastUpdatedAt) }}
            </span>
          </div>
        </div>
      </gl-link>
    </div>
  </visibility-change-detector>
</template>
