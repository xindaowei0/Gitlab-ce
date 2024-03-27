<script>
import { GlButton } from '@gitlab/ui';
import { groupBy } from 'lodash';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import UserAvatarImage from '~/vue_shared/components/user_avatar/user_avatar_image.vue';
import { __, sprintf } from '~/locale';

export default {
  components: {
    GlButton,
    UserAvatarImage,
  },
  props: {
    collapsedLimit: {
      type: Number,
      required: true,
    },
    recipients: {
      type: Array,
      required: true,
    },
  },
  data() {
    return {
      isShowingMoreRecipients: false,
    };
  },
  computed: {
    lessRecipients() {
      return this.uniqueRecipients.slice(0, this.collapsedLimit);
    },
    visibleRecipients() {
      return this.isShowingMoreRecipients ? this.uniqueRecipients : this.lessRecipients;
    },
    hasMoreRecipients() {
      return this.recipients.length > this.collapsedLimit;
    },
    toggleLabel() {
      let label = '';
      if (this.isShowingMoreRecipients) {
        label = __('- show less');
      } else {
        label = sprintf(__('+ %{moreCount} more'), {
          moreCount: this.uniqueRecipients.length - this.collapsedLimit,
        });
      }

      return label;
    },
    uniqueRecipients() {
      return Object.entries(groupBy(this.recipients, 'user.id')).map(([, values]) => {
        return values[0];
      });
    },
  },
  methods: {
    getIdFromGraphQLId(graphQLId) {
      return getIdFromGraphQLId(graphQLId);
    },
    toggleMoreRecipients() {
      this.isShowingMoreRecipients = !this.isShowingMoreRecipients;
    },
  },
};
</script>

<template>
  <div class="gl-display-flex gl-flex-wrap gl-gap-3">
    <a
      v-for="{ user } in visibleRecipients"
      :key="user.id"
      :href="user.webUrl"
      :data-user-id="getIdFromGraphQLId(user.id)"
      :data-username="user.username"
      class="author-link js-user-link gl-display-inline-block gl-rounded-full"
    >
      <user-avatar-image
        :img-src="user.avatarUrl"
        :size="24"
        :img-alt="user.name"
        css-classes="gl-mr-0!"
        tooltip-placement="bottom"
      />
    </a>
    <gl-button
      v-if="hasMoreRecipients"
      category="tertiary"
      size="small"
      @click="toggleMoreRecipients"
    >
      {{ toggleLabel }}
    </gl-button>
  </div>
</template>
