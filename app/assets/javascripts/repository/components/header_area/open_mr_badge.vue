<script>
import { GlBadge } from '@gitlab/ui';
import { sprintf, __ } from '~/locale';
import getOpenMrCountsForBlobPath from '~/repository/queries/open_mr_counts.query.graphql';
import { nDaysBefore } from '~/lib/utils/datetime/date_calculation_utility';
import { toYmd } from '~/analytics/shared/utils';
import { createAlert } from '~/alert';
import { logError } from '~/lib/logger';

const OPEN_MR_AGE_LIMIT_DAYS = 30;

export default {
  components: {
    GlBadge,
  },
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    blobPath: {
      type: String,
      required: true,
    },
    currentRef: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      openMrsCount: null,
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
  },
  apollo: {
    openMrsCount: {
      query: getOpenMrCountsForBlobPath,
      variables() {
        return {
          projectPath: this.projectPath,
          targetBranch: [this.currentRef],
          blobPath: this.blobPath,
          createdAfter: this.createdAfter,
        };
      },
      update({ project: { mergeRequests: { count } = {} } = {} } = {}) {
        return count;
      },
      error(error) {
        logError(
          `Failed to fetch merge request count. See exception details for more information.`,
          error,
        );
        createAlert({
          message: __(
            'An error occurred while fetching merge requests that refer to this blob, please try again.',
          ),
        });
      },
    },
  },
};
</script>

<template>
  <gl-badge v-if="showBadge" variant="success" icon="merge-request">
    {{ openMRsCountText }}
  </gl-badge>
</template>

<style scoped></style>
