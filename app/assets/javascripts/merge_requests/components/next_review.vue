<script>
import { GlAlert, GlDisclosureDropdown, GlIcon, GlButton, GlButtonGroup } from '@gitlab/ui';
import eventHub from '~/notes/event_hub';
import reviewRequestsQuery from '~/merge_request_dashboard/queries/reviewer.query.graphql';
import nextReviewQuery from '../queries/next_review.query.graphql';

export default {
  apollo: {
    nextMergeRequest: {
      query: nextReviewQuery,
      skip() {
        return !this.showAlert;
      },
      update: (d) => d.currentUser?.reviewRequestedMergeRequests?.nodes?.[0],
    },
    mergeRequests: {
      query: reviewRequestsQuery,
      skip() {
        return !this.showAlert;
      },
      variables: {
        reviewStates: ['UNAPPROVED', 'UNREVIEWED'],
        perPage: 20,
      },
      update: (d) => d.currentUser?.mergeRequests?.nodes || [],
    },
  },
  components: {
    GlAlert,
    GlDisclosureDropdown,
    GlIcon,
    GlButton,
    GlButtonGroup,
  },
  data() {
    return {
      nextMergeRequest: null,
      mergeRequests: [],
      showAlert: false,
    };
  },
  computed: {
    mappedMergeRequests() {
      return this.mergeRequests.map((mergeRequest) => ({
        ...mergeRequest,
        text: mergeRequest.title,
        href: mergeRequest.webUrl,
      }));
    },
  },
  mounted() {
    eventHub.$on('submitted.review', this.toggleAlert);
  },
  methods: {
    toggleAlert() {
      this.showAlert = true;
    },
  },
};
</script>

<template>
  <gl-alert
    v-if="showAlert && nextMergeRequest"
    key="info"
    :title="__('Review submitted')"
    :dismissible="false"
    class="gl-mt-5"
  >
    {{
      __(
        'Your review has been submitted successfully. You have more reviews requested. Would you like to review the next merge request?',
      )
    }}
    <template #actions>
      <gl-button-group>
        <gl-button variant="info" :href="nextMergeRequest.webUrl">
          {{ __('Review merge request') }}
        </gl-button>
        <gl-disclosure-dropdown
          v-if="mergeRequests.length"
          :items="mappedMergeRequests"
          variant="info"
        >
          <template #list-item="{ item }">
            <strong>{{ item.text }}</strong>
            <div class="gl-mt-3 gl-flex gl-gap-3">
              <div class="gl-whitespace-nowrap">
                <gl-icon name="comments" class="!gl-align-middle" />
                {{ item.userNotesCount }}
              </div>
              <div class="gl-whitespace-nowrap">
                <gl-icon name="doc-code" />
                <span>{{ item.diffStatsSummary.fileCount }}</span>
              </div>
              <div class="gl-flex gl-items-center gl-font-bold gl-text-green-600">
                <span>+</span>
                <span>{{ item.diffStatsSummary.additions }}</span>
              </div>
              <div class="gl-flex gl-items-center gl-font-bold gl-text-red-500">
                <span>−</span>
                <span>{{ item.diffStatsSummary.deletions }}</span>
              </div>
            </div>
          </template>
        </gl-disclosure-dropdown>
      </gl-button-group>
    </template>
  </gl-alert>
  <gl-alert
    v-else-if="showAlert"
    key="success"
    :title="__('Review submitted')"
    variant="success"
    class="gl-mt-5"
  >
    {{ __('Your review has been submitted. You have no more requested reviews!') }}
    <gl-emoji data-name="tada" />
  </gl-alert>
</template>
