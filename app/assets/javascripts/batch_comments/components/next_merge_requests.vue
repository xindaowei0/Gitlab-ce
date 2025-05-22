<script>
import { GlEmptyState, GlLink, GlIcon, GlSprintf, GlButton, GlSkeletonLoader } from '@gitlab/ui';
import emptyMergeRequestsStateSvg from '@gitlab/svgs/dist/illustrations/empty-state/empty-merge-requests-md.svg';
import UserAvatarImage from '~/vue_shared/components/user_avatar/user_avatar_image.vue';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import reviewRequestsQuery from '~/merge_request_dashboard/queries/reviewer.query.graphql';
import StatusBadge from '~/merge_request_dashboard/components/status_badge.vue';

export default {
  apollo: {
    mergeRequests: {
      query: reviewRequestsQuery,
      variables() {
        return {
          perPage: 10,
          reviewStates: ['REVIEW_STARTED', 'UNREVIEWED', 'UNAPPROVED'],
        };
      },
      update: (d) => d.currentUser?.mergeRequests?.nodes ?? [],
    },
  },
  components: {
    GlEmptyState,
    GlLink,
    GlIcon,
    GlSprintf,
    GlButton,
    GlSkeletonLoader,
    UserAvatarImage,
    TimeAgoTooltip,
    StatusBadge,
  },
  inject: ['mergeRequestDashboardPath'],
  data() {
    return {
      mergeRequests: [],
    };
  },
  svgPath: emptyMergeRequestsStateSvg,
};
</script>

<template>
  <div :class="{ 'gl-text-center': !mergeRequests.length }">
    <div
      v-if="$apollo.queries.mergeRequests.loading"
      class="gl-rounded-base gl-bg-subtle gl-px-5 gl-py-4"
    >
      <gl-skeleton-loader :lines="2" />
    </div>
    <div v-else-if="mergeRequests.length">
      <h5 class="gl-mb-3 gl-mt-0 gl-text-lg">
        {{ __('Would you like to select another merge request to review?') }}
      </h5>
      <div class="gl-rounded-base gl-bg-subtle">
        <div
          v-for="(mergeRequest, index) in mergeRequests"
          :key="mergeRequest.id"
          class="gl-grid gl-grid-cols-2 gl-gap-3 gl-px-5 gl-py-4"
          :class="{ 'gl-border-b': index !== mergeRequests.length - 1 }"
        >
          <status-badge
            :merge-request="mergeRequest"
            list-id="reviews_requested"
            class="gl-w-fit"
          />
          <div class="gl-content-center gl-text-right gl-text-sm gl-text-subtle">
            <gl-sprintf :message="__('Updated %{updatedAt}')">
              <template #updatedAt>
                <time-ago-tooltip :time="mergeRequest.updatedAt" />
              </template>
            </gl-sprintf>
          </div>
          <div class="gl-col-span-2">
            <gl-link
              :href="mergeRequest.webUrl"
              class="gl-font-bold gl-text-default hover:gl-text-default"
            >
              {{ mergeRequest.title }}
            </gl-link>
            <div class="gl-mb-2 gl-mt-2 gl-text-sm gl-text-subtle">
              <gl-sprintf :message="__('%{reference} %{author} %{stats} %{milestone}')">
                <template #reference>{{ mergeRequest.reference }}</template>
                <template #author>
                  <gl-link
                    :href="mergeRequest.author.webUrl"
                    class="gl-mx-2 gl-inline-flex gl-align-bottom gl-text-subtle"
                  >
                    <user-avatar-image
                      :img-src="mergeRequest.author.avatarUrl"
                      img-alt=""
                      :size="16"
                      lazy
                    />
                    <span class="gl-sr-only">{{ mergeRequest.author.name }}</span>
                  </gl-link>
                </template>
                <template #milestone>
                  <template v-if="mergeRequest.milestone">
                    <gl-icon :size="16" name="milestone" />
                    {{ mergeRequest.milestone.title }}
                  </template>
                </template>
                <template #stats>
                  <div
                    v-if="mergeRequest.diffStatsSummary.fileCount"
                    class="gl-mr-2 gl-inline-flex gl-gap-2"
                  >
                    <div class="gl-whitespace-nowrap">
                      <gl-icon name="doc-new" />
                      <span>{{ mergeRequest.diffStatsSummary.fileCount }}</span>
                    </div>
                    <div class="gl-flex gl-items-center gl-text-success">
                      <span>+</span>
                      <span>{{ mergeRequest.diffStatsSummary.additions }}</span>
                    </div>
                    <div class="gl-flex gl-items-center gl-text-danger">
                      <span>−</span>
                      <span>{{ mergeRequest.diffStatsSummary.deletions }}</span>
                    </div>
                  </div>
                </template>
              </gl-sprintf>
            </div>
          </div>
        </div>
      </div>
    </div>
    <gl-empty-state v-else :svg-path="$options.svgPath" content-class="gl-pb-0">
      <template #title>
        <h4 class="gl-m-0 gl-text-lg">{{ __('You have no more review requests!') }} 🎉</h4>
      </template>
    </gl-empty-state>
    <gl-button
      v-if="!$apollo.queries.mergeRequests.loading"
      :href="mergeRequestDashboardPath"
      class="gl-mt-4"
    >
      {{ __('Go to your merge requests') }}
    </gl-button>
  </div>
</template>
