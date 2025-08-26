<script>
import { GlIcon, GlLink } from '@gitlab/ui';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import { InternalEvents } from '~/tracking';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { formatNumberWithScale } from '~/lib/utils/number_utils';
import mergeRequestsWidgetMetadataQuery from '../graphql/queries/merge_requests_widget_metadata.query.graphql';
import {
  EVENT_USER_FOLLOWS_LINK_ON_HOMEPAGE,
  TRACKING_LABEL_MERGE_REQUESTS,
  TRACKING_PROPERTY_REVIEW_REQUESTED,
  TRACKING_PROPERTY_ASSIGNED_TO_YOU,
} from '../tracking_constants';
import VisibilityChangeDetector from './visibility_change_detector.vue';

export default {
  name: 'MergeRequestsWidget',
  components: {
    GlIcon,
    GlLink,
    VisibilityChangeDetector,
  },
  mixins: [timeagoMixin, InternalEvents.mixin()],
  inject: [
    'duoCodeReviewBotUsername',
    'mergeRequestsReviewRequestedTitle',
    'mergeRequestsYourMergeRequestsTitle',
  ],

  props: {
    reviewRequestedPath: {
      type: String,
      required: true,
    },
    assignedToYouPath: {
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
      query: mergeRequestsWidgetMetadataQuery,
      variables() {
        return {
          duoCodeReviewBotUsername: this.duoCodeReviewBotUsername,
        };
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
    reviewRequestedCount() {
      const count = this.metadata.reviewRequestedMergeRequests?.count;
      return count !== undefined ? this.formatCount(count) : '-';
    },
    reviewRequestedLastUpdatedAt() {
      return this.metadata?.reviewRequestedMergeRequests?.nodes?.[0]?.updatedAt ?? null;
    },
    assignedCount() {
      const count = this.metadata.assignedMergeRequests?.count;
      return count !== undefined ? this.formatCount(count) : '-';
    },
    assignedLastUpdatedAt() {
      return this.metadata?.assignedMergeRequests?.nodes?.[0]?.updatedAt ?? null;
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
    handleReviewRequestedClick() {
      this.trackEvent(EVENT_USER_FOLLOWS_LINK_ON_HOMEPAGE, {
        label: TRACKING_LABEL_MERGE_REQUESTS,
        property: TRACKING_PROPERTY_REVIEW_REQUESTED,
      });
    },
    handleAssignedClick() {
      this.trackEvent(EVENT_USER_FOLLOWS_LINK_ON_HOMEPAGE, {
        label: TRACKING_LABEL_MERGE_REQUESTS,
        property: TRACKING_PROPERTY_ASSIGNED_TO_YOU,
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
        :href="reviewRequestedPath"
        :aria-label="`Review requested: ${reviewRequestedCount} merge requests`"
        variant="meta"
        @click="handleReviewRequestedClick"
      >
        <div>
          <div v-if="hasError" class="gl-m-2">
            <p class="gl-mb-2 gl-text-red-500">
              {{ s__('HomePageMergeRequestsWidget|Error loading data') }}
            </p>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ mergeRequestsReviewRequestedTitle }}
            </p>
          </div>
          <div v-else>
            <div class="gl-m-2 gl-flex gl-items-center gl-gap-4">
              <h1 class="gl-heading-1 gl-mb-0" data-testid="review-requested-count">
                {{ reviewRequestedCount }}
              </h1>
              <gl-icon name="merge-request" :size="16" />
            </div>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ mergeRequestsReviewRequestedTitle }}
            </p>
            <span
              v-if="reviewRequestedLastUpdatedAt"
              data-testid="review-requested-last-updated-at"
              class="gl-text-sm gl-text-gray-400 gl-text-subtle"
            >
              {{ timeFormatted(reviewRequestedLastUpdatedAt) }}
            </span>
          </div>
        </div>
      </gl-link>
      <gl-link
        class="gl-border gl-flex-1 gl-cursor-pointer gl-rounded-lg gl-border-subtle gl-bg-subtle gl-px-4 gl-py-4 hover:gl-bg-gray-10 dark:hover:gl-bg-alpha-light-8"
        :href="assignedToYouPath"
        :aria-label="`Assigned to you: ${assignedCount} merge requests`"
        test-id="assigned-to-you-card"
        variant="meta"
        @click="handleAssignedClick"
      >
        <div>
          <div v-if="hasError" class="gl-m-2">
            <p class="gl-mb-2 gl-text-red-500">
              {{ s__('HomePageMergeRequestsWidget|Error loading data') }}
            </p>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ mergeRequestsYourMergeRequestsTitle }}
            </p>
          </div>
          <div v-else>
            <div class="gl-m-2 gl-flex gl-items-center gl-gap-4">
              <h1 class="gl-heading-1 gl-mb-0" data-testid="assigned-count">{{ assignedCount }}</h1>
              <gl-icon name="merge-request" :size="16" />
            </div>
            <p class="gl-text-size-h3 gl-text-default-400 gl-mb-0">
              {{ mergeRequestsYourMergeRequestsTitle }}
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
    </div>
  </visibility-change-detector>
</template>
