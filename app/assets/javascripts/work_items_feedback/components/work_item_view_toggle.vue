<script>
import { GlBadge, GlPopover, GlLink, GlToggle } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { __ } from '~/locale';
import UserCalloutDismisser from '~/vue_shared/components/user_callout_dismisser.vue';
import getUserPreferences from '../graphql/user_preferences.query.graphql';
import setUseWorkItemsView from '../graphql/set_use_work_items_view.mutation.graphql';

export default {
  name: 'WorkItemFeedback',
  components: {
    GlBadge,
    GlPopover,
    GlLink,
    GlToggle,
    UserCalloutDismisser,
  },
  data() {
    return {
      currentUser: {},
      feedbackIssue: 'https://gitlab.com/gitlab-org/gitlab/-/issues/463598',
    };
  },
  apollo: {
    currentUser: {
      query: getUserPreferences,
    },
  },
  methods: {
    setWorkItemsView(val) {
      this.$apollo.mutate({
        mutation: setUseWorkItemsView,
        variables: {
          useWorkItemsView: val,
        },
        update: (cache, { data: { userPreferencesUpdate } }) => {
          cache.modify({
            id: cache.identify(this.currentUser),
            fields: {
              userPreferences(existingPreferences = {}) {
                return {
                  ...existingPreferences,
                  ...userPreferencesUpdate.userPreferences,
                };
              },
            },
          });

          window.location.reload();
        },
      });
    },
  },
  badgeId: uniqueId(),
  i18n: {
    previewWorkItems: __(
      'Preview the new issues experience, with real time updates and refreshed design. Some features are not yet supported, see feedback issue for details.',
    ),
    leaveFeedback: __('Leave feedback'),
  },
};
</script>

<template>
  <div class="gl-flex gl-content-center">
    <gl-badge :id="$options.badgeId" variant="info" icon="information-o" href="#">
      <gl-toggle
        :value="currentUser.userPreferences?.useWorkItemsView"
        :label="__('New issues view')"
        label-position="left"
        @change="setWorkItemsView"
      />
    </gl-badge>
    <user-callout-dismisser feature-name="issues-work-items">
      <template #default="{ dismiss, shouldShowCallout }">
        <gl-popover
          :target="$options.badgeId"
          :show="shouldShowCallout"
          data-testid="work-item-feedback-popover"
          triggers="focus click manual blur"
          placement="bottom"
          show-close-button
          title="New issues view"
          @close-button-clicked="dismiss"
          >{{ $options.i18n.previewWorkItems }}<br />
          <gl-link target="_blank" :href="feedbackIssue">{{ $options.i18n.leaveFeedback }}</gl-link>
        </gl-popover>
      </template>
    </user-callout-dismisser>
  </div>
</template>
