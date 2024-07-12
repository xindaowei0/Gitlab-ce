<script>
import { GlModal, GlModalDirective } from '@gitlab/ui';

import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import AwardsList from '~/vue_shared/components/awards_list.vue';
import AwardsListDetail from '~/vue_shared/components/awards_list_detail.vue';
import { getMutation, optimisticAwardUpdate } from '../../notes/award_utils';

export default {
  components: {
    GlModal,
    AwardsList,
    AwardsListDetail,
  },
  directives: {
    GlModal: GlModalDirective,
  },
  inject: ['isGroup'],
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    workItemIid: {
      type: String,
      required: true,
    },
    note: {
      type: Object,
      required: true,
    },
    isModal: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    awards() {
      return this.note.awardEmoji.nodes.map((award) => {
        return {
          ...award,
          user: {
            ...award.user,
            id: getIdFromGraphQLId(award.user.id),
          },
        };
      });
    },
    hasAwardEmojiPermission() {
      return this.note.userPermissions.awardEmoji;
    },
    currentUserId() {
      return window.gon.current_user_id;
    },
  },
  methods: {
    async handleAward(name) {
      if (!this.hasAwardEmojiPermission) {
        return;
      }

      const { mutation, mutationName, errorMessage } = getMutation({ note: this.note, name });

      try {
        await this.$apollo.mutate({
          mutation,
          variables: {
            awardableId: this.note.id,
            name,
          },
          optimisticResponse: {
            [mutationName]: {
              errors: [],
            },
          },
          update: optimisticAwardUpdate({
            note: this.note,
            name,
            fullPath: this.fullPath,
            isGroup: this.isGroup,
            workItemIid: this.workItemIid,
          }),
        });
      } catch (error) {
        this.$emit('error', errorMessage);
        Sentry.captureException(error);
      }
    },
    handleContextmenu() {
      this.$refs.awardsList.show();
    },
  },
};
</script>

<template>
  <div v-if="awards.length">
    <awards-list
      :awards="awards"
      :can-award-emoji="hasAwardEmojiPermission"
      :current-user-id="currentUserId"
      class="gl-px-2"
      @award="handleAward($event)"
      @contextmenu="handleContextmenu"
    />
    <gl-modal
      ref="awardsList"
      modal-id="awards-list"
      size="sm"
      header-class="gl-p-3"
      body-class="gl-px-3! gl-py-0!"
      :title="__('Reactions')"
      :hide-footer="true"
      static
      scrollable
    >
      <awards-list-detail :awards="awards" />
    </gl-modal>
  </div>
</template>
