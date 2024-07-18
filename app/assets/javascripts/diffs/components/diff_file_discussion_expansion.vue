<script>
import { GlAvatarLink, GlAvatar, GlButton, GlSprintf, GlLink } from '@gitlab/ui';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';

export default {
  components: {
    GlAvatarLink,
    GlAvatar,
    GlButton,
    GlSprintf,
    GlLink,
    TimeAgoTooltip,
  },
  props: {
    discussion: {
      type: Object,
      required: true,
    },
  },
  computed: {
    firstNote() {
      return this.discussion.notes[0];
    },
    lastNote() {
      return this.discussion.notes.at(-1);
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-items-center gl-bg-subtle gl-py-3 gl-px-5 gl-border-b">
    <gl-avatar-link
      target="_blank"
      :href="firstNote.author.path"
      :data-user-id="firstNote.author.id"
      :data-username="firstNote.author.username"
      class="js-user-link"
    >
      <gl-avatar :size="24" :src="firstNote.author.avatar_url" :alt="firstNote.author.name" />
    </gl-avatar-link>
    <div class="gl-ml-3">
      <gl-button variant="link" class="!gl-align-text-top" @click="$emit('toggle', discussion)">
        {{ n__('%d comment', '%d comments', discussion.notes.length) }}
      </gl-button>
      <span class="gl-text-secondary">
        <gl-sprintf :message="__('Last comment by %{author} %{timeago}')">
          <template #author>
            <gl-link
              :href="lastNote.author.path"
              class="gl-text-body author-link js-user-link"
              :data-user-id="lastNote.author.id"
              :data-username="lastNote.author.username"
            >
              {{ lastNote.author.name }}
            </gl-link>
          </template>
          <template #timeago>
            <time-ago-tooltip :time="lastNote.created_at" tooltip-placement="bottom" />
          </template>
        </gl-sprintf>
      </span>
    </div>
  </div>
</template>
