<script>
import {
  GlLink,
  GlIcon,
  GlAvatarsInline,
  GlAvatarLink,
  GlAvatar,
  GlTooltipDirective,
} from '@gitlab/ui';
import { s__, sprintf } from '~/locale';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';

export default {
  components: {
    GlLink,
    GlIcon,
    GlAvatarsInline,
    GlAvatarLink,
    GlAvatar,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    mergeRequest: {
      type: Object,
      required: true,
    },
  },
  computed: {
    assignees() {
      return this.mergeRequest.assignees.nodes;
    },
    stateIconClass() {
      return {
        'gl-text-green-500': this.mergeRequest.state === 'opened',
        'gl-text-red-500': this.mergeRequest.state === 'closed',
        'gl-text-blue-500': this.mergeRequest.state === 'merged',
      };
    },
    stateIcon() {
      const stateIcons = {
        opened: 'merge-request',
        merged: 'merge',
        closed: 'merge-request-close',
      };
      return stateIcons[this.mergeRequest.state];
    },
    assigneesCollapsedTooltip() {
      if (this.assignees.length > 2) {
        return sprintf(s__('WorkItem|%{count} more assignees'), {
          count: this.assignees.length - 2,
        });
      }
      return '';
    },
    mrTitleClass() {
      return {
        'gl-w-full!': !this.assignees.length,
        'gl-w-5/6': this.assignees.length >= 2,
        'gl-w-11/12': this.assignees.length === 1,
        'gfm gfm-merge_request gl-text-gray-900 gl-hover-text-gray-900 gl-hover-text-decoration-underline': true,
      };
    },
    projectPath() {
      return `${this.mergeRequest.project.namespace.path}/${this.mergeRequest.project.name}`;
    },
    milestoneId() {
      return this.mergeRequest.milestone?.id;
    },
    mergeRequestId() {
      return getIdFromGraphQLId(this.mergeRequest.id);
    },
    projectId() {
      return getIdFromGraphQLId(this.mergeRequest.project.id);
    },
  },
  methods: {
    getAuthorId(author) {
      return getIdFromGraphQLId(author.id);
    },
  },
};
</script>
<template>
  <div class="gl-flex gl-flex-grow-1 gl-break-words gl-w-full gl-gap-2 gl-mb-2">
    <div>
      <gl-icon :name="stateIcon" :class="stateIconClass" />
    </div>
    <div class="gl-flex gl-items-center gl-justify-between gl-w-full">
      <gl-link
        :href="mergeRequest.webUrl"
        :class="mrTitleClass"
        :data-project="projectId"
        :data-merge-request="mergeRequestId"
        data-reference-type="merge_request"
        :data-project-path="projectPath"
        :data-iid="mergeRequest.iid"
        :data-milestone="milestoneId"
        :data-mr-title="mergeRequest.title"
        data-placement="left"
      >
        <div class="gl-whitespace-nowrap gl-text-overflow-ellipsis gl-overflow-hidden">
          {{ mergeRequest.title }}
        </div>
      </gl-link>
      <gl-avatars-inline
        v-if="assignees.length"
        :avatars="assignees"
        collapsed
        :max-visible="1"
        :avatar-size="16"
        badge-tooltip-prop="name"
        :badge-sr-only-text="assigneesCollapsedTooltip"
        class="gl-whitespace-nowrap"
      >
        <template #avatar="{ avatar }">
          <gl-avatar-link
            v-gl-tooltip
            :href="avatar.webUrl"
            :title="avatar.name"
            :data-user-id="getAuthorId(avatar)"
            :data-username="avatar.username"
          >
            <gl-avatar :alt="avatar.name" :src="avatar.avatarUrl" :size="16" />
          </gl-avatar-link>
        </template>
      </gl-avatars-inline>
    </div>
  </div>
</template>
