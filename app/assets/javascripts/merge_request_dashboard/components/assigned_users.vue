<script>
import { GlIcon, GlAvatarsInline, GlAvatarLink, GlAvatar, GlTooltipDirective } from '@gitlab/ui';
import { __, n__, sprintf } from '~/locale';

const MAX_VISIBLE_USERS = 3;
const REVIEW_STATE_ICONS = {
  APPROVED: {
    name: 'check-circle',
    class: 'gl-bg-green-100 gl-text-green-500',
  },
  REQUESTED_CHANGES: {
    name: 'error',
    class: 'gl-bg-red-100 gl-text-red-500',
  },
  REVIEWED: {
    name: 'comment-lines',
    class: 'gl-bg-blue-100 gl-text-blue-500',
  },
};

export default {
  components: {
    GlIcon,
    GlAvatarsInline,
    GlAvatarLink,
    GlAvatar,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    users: {
      type: Array,
      required: true,
    },
    type: {
      type: String,
      required: true,
    },
  },
  computed: {
    usersBadgeSrOnlyText() {
      if (this.type === 'ASSIGNEES') {
        return n__(
          '%d additional assignee',
          '%d additional assignees',
          this.users.length - MAX_VISIBLE_USERS,
        );
      }

      return n__(
        '%d additional reviewer',
        '%d additional reviewers',
        this.users.length - MAX_VISIBLE_USERS,
      );
    },
  },
  methods: {
    reviewStateIcon(user) {
      return REVIEW_STATE_ICONS[user.mergeRequestInteraction?.reviewState];
    },
    tooltipTitle(user) {
      if (this.type === 'ASSIGNEES') {
        return sprintf(__('Assigned to %{name}'), { name: user.name });
      }

      switch (user.mergeRequestInteraction?.reviewState) {
        case 'REQUESTED_CHANGES':
          return sprintf(__('%{name} requested changes'), { name: user.name });
        case 'REVIEWED':
          return sprintf(__('%{name} left feedback'), { name: user.name });
        case 'APPROVED':
          return sprintf(__('Approved by %{name}'), { name: user.name });
        default:
          return sprintf(__('Review requested from %{name}'), { name: user.name });
      }
    },
  },
  MAX_VISIBLE_USERS,
  REVIEW_STATE_ICONS,
};
</script>

<template>
  <div class="gl-flex gl-justify-center mr-users-list">
    <gl-avatars-inline
      v-if="users.length"
      :avatars="users"
      collapsed
      :avatar-size="32"
      :max-visible="$options.MAX_VISIBLE_USERS"
      :badge-sr-only-text="usersBadgeSrOnlyText"
    >
      <template #avatar="{ avatar: user }">
        <gl-avatar-link
          v-gl-tooltip.viewport.top
          :title="tooltipTitle(user)"
          target="blank"
          :href="user.webUrl"
          class="gl-relative"
        >
          <gl-avatar :src="user.avatarUrl" :size="32" />
          <span
            v-if="reviewStateIcon(user)"
            class="gl-absolute -gl-bottom-2 -gl-right-2 gl-rounded-full gl-p-1 gl-w-5 gl-h-5 gl-flex gl-justify-center gl-items-center"
            :class="reviewStateIcon(user).class"
          >
            <gl-icon :name="reviewStateIcon(user).name" class="gl-block" :size="12" />
          </span>
        </gl-avatar-link>
      </template>
    </gl-avatars-inline>
    <gl-icon v-else name="dash" />
  </div>
</template>

<style>
.mr-users-list .gl-avatars-inline-child,
.mr-users-list .gl-avatars-inline-badge,
.mr-users-list .gl-avatar-link {
  -webkit-mask: none !important;
  mask: none !important;
}

.mr-users-list .gl-avatar {
  outline: 2px solid #fff;
  outline-offset: 0;
}
</style>
