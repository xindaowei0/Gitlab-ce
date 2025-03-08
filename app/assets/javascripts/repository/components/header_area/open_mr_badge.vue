<script>
import { GlBadge, GlPopover, GlSkeletonLoader } from '@gitlab/ui';
import { sprintf, __ } from '~/locale';
import getOpenMrCountForBlobPath from '~/repository/queries/open_mr_counts.query.graphql';
import getOpenMrsForBlobPath from '~/repository/queries/open_mr.query.graphql';
import { nDaysBefore } from '~/lib/utils/datetime/date_calculation_utility';
import { toYmd } from '~/analytics/shared/utils';
import { logError } from '~/lib/logger';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import MergeRequestListItem from './merge_request_list_item.vue';

const OPEN_MR_AGE_LIMIT_DAYS = 30;

export default {
  components: {
    GlBadge,
    GlPopover,
    GlSkeletonLoader,
    MergeRequestListItem,
  },
  inject: ['currentRef'],
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    blobPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      openMrsCount: null,
      openMrs: [],
      isLoadingMrs: false,
    };
  },
  computed: {
    openMRsCountText() {
      return sprintf(__('%{count} open'), { count: this.openMrsCount });
    },
    createdAfter() {
      const lookbackDate = nDaysBefore(new Date(), OPEN_MR_AGE_LIMIT_DAYS - 1, { utc: true });
      return toYmd(lookbackDate);
    },
    isLoading() {
      return this.$apollo.queries.loading;
    },
    showBadge() {
      return !this.isLoading && this.openMrsCount > 0;
    },
    queryVariables() {
      return {
        projectPath: this.projectPath,
        targetBranch: [this.currentRef],
        blobPath: this.blobPath,
        createdAfter: this.createdAfter,
      };
    },
  },
  apollo: {
    openMrsCount: {
      query: getOpenMrCountForBlobPath,
      variables() {
        return this.queryVariables;
      },
      update({ project: { mergeRequests: { count } = {} } = {} } = {}) {
        return count;
      },
      error(error) {
        logError(
          `Failed to fetch merge request count. See exception details for more information.`,
          error,
        );
        Sentry.captureException(error);
      },
    },
  },
  methods: {
    async fetchOpenMrs() {
      this.isLoadingMrs = true;
      try {
        const { data } = await this.$apollo.query({
          query: getOpenMrsForBlobPath,
          variables: this.queryVariables,
        });

        this.openMrs = data?.project?.mergeRequests?.nodes || [];
      } catch (error) {
        logError(
          `Failed to fetch merge requests. See exception details for more information.`,
          error,
        );
        Sentry.captureException(error);
      } finally {
        this.isLoadingMrs = false;
      }
    },
    onShowPopover() {
      this.fetchOpenMrs();
    },
    isLastItem(index) {
      return index === this.openMrs.length - 1;
    },
  },
};
</script>

<template>
  <div id="open-mr-badge">
    <gl-badge v-if="showBadge" variant="success" icon="merge-request">
      {{ openMRsCountText }}
    </gl-badge>
    <gl-popover
      target="open-mr-badge"
      boundary="viewport"
      placement="bottomleft"
      @show="onShowPopover"
    >
      <gl-skeleton-loader v-if="!openMrs.length || isLoadingMrs" :height="15">
        <rect width="250" height="15" rx="4" />
      </gl-skeleton-loader>
      <div v-for="(mergeRequest, index) in openMrs" v-else :key="mergeRequest.iid">
        <merge-request-list-item :merge-request="mergeRequest" :show-border="isLastItem(index)" />
      </div>
    </gl-popover>
  </div>
</template>
