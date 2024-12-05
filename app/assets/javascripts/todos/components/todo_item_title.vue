<script>
import { GlIcon, GlBadge } from '@gitlab/ui';
import StatusBadge from '~/issuable/components/status_badge.vue';
import { s__ } from '~/locale';
import { STATUS_OPEN, TYPE_ALERT, TYPE_ISSUE, TYPE_MERGE_REQUEST } from '~/issues/constants';
import {
  TODO_ACTION_TYPE_MEMBER_ACCESS_REQUESTED,
  TODO_TARGET_TYPE_ALERT,
  TODO_TARGET_TYPE_DESIGN,
  TODO_TARGET_TYPE_EPIC,
  TODO_TARGET_TYPE_ISSUE,
  TODO_TARGET_TYPE_MERGE_REQUEST,
  TODO_TARGET_TYPE_PIPELINE,
  TODO_TARGET_TYPE_SSH_KEY,
} from '../constants';

export default {
  components: {
    StatusBadge,
    GlIcon,
    GlBadge,
  },
  props: {
    todo: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      isLoading: false,
    };
  },
  computed: {
    isHiddenBySaml() {
      return !this.todo.targetEntity;
    },
    isIssue() {
      return this.todo.targetType === TODO_TARGET_TYPE_ISSUE;
    },
    isMergeRequest() {
      return this.todo.targetType === TODO_TARGET_TYPE_MERGE_REQUEST;
    },
    isAlert() {
      return this.todo.targetType === TODO_TARGET_TYPE_ALERT;
    },
    isDesign() {
      return this.todo.targetType === TODO_TARGET_TYPE_DESIGN;
    },
    isMemberAccessRequestAction() {
      return this.todo.action === TODO_ACTION_TYPE_MEMBER_ACCESS_REQUESTED;
    },
    issuableType() {
      if (this.isMergeRequest) {
        return TYPE_MERGE_REQUEST;
      }

      if (this.isIssue) {
        return TYPE_ISSUE;
      }

      if (this.isAlert) {
        return TYPE_ALERT;
      }

      throw new Error(`Unknown target type: ${this.todo.targetType}`);
    },
    issuableState() {
      if (this.isMergeRequest) {
        return this.todo.targetEntity?.mergeRequestState;
      }

      if (this.isIssue) {
        return this.todo.targetEntity?.issueState;
      }

      if (this.isAlert) {
        return this.todo.targetEntity?.alertState;
      }

      throw new Error(`Unknown target type: ${this.todo.targetType}`);
    },
    showStatusBadge() {
      if (this.isHiddenBySaml) {
        return false;
      }
      return (
        (this.isMergeRequest || this.isIssue || this.isAlert) && this.issuableState !== STATUS_OPEN
      );
    },
    targetTitle() {
      if (this.isHiddenBySaml) {
        return this.$options.i18n.hiddenTodoTitle;
      }
      if (this.isDesign || this.isMemberAccessRequestAction) {
        return '';
      }

      return this.todo.targetEntity?.name ?? '';
    },
    targetReference() {
      if (this.isHiddenBySaml) {
        return '';
      }
      return this.todo.targetEntity?.reference ?? '';
    },
    parentPath() {
      if (this.todo.group) {
        return this.todo.group.fullName;
      }

      if (this.todo.project) {
        return this.todo.project.nameWithNamespace;
      }

      return '';
    },
    showSeparator() {
      if (this.isHiddenBySaml) {
        return false;
      }
      if (this.targetTitle) {
        if (this.parentPath) {
          return true;
        }
        if (this.targetReference) {
          return true;
        }
      }
      return false;
    },
    icon() {
      if (this.isHiddenBySaml) {
        return null;
      }
      switch (this.todo.targetType) {
        case TODO_TARGET_TYPE_ISSUE:
          return 'issues';
        case TODO_TARGET_TYPE_MERGE_REQUEST:
          return 'merge-request';
        case TODO_TARGET_TYPE_PIPELINE:
          return 'pipeline';
        case TODO_TARGET_TYPE_ALERT:
          return 'status-alert';
        case TODO_TARGET_TYPE_DESIGN:
          return 'issues';
        case TODO_TARGET_TYPE_SSH_KEY:
          return 'token';
        case TODO_TARGET_TYPE_EPIC:
          return 'epic';
        default:
          return null;
      }
    },
  },
  i18n: {
    removed: s__('Todos|(removed)'),
    hiddenTodoTitle: s__('Todos|Log in with SAML to see this to-do item.'),
    hiddenTodoBadgeText: s__('Todos|Hidden'),
  },
};
</script>

<template>
  <div
    class="gl-flex gl-items-center gl-gap-2 gl-overflow-hidden gl-whitespace-nowrap gl-px-2 gl-pb-3 gl-pt-2 gl-text-sm gl-text-subtle sm:gl-mr-0 sm:gl-pr-4 md:gl-mb-1"
  >
    <status-badge v-if="showStatusBadge" :issuable-type="issuableType" :state="issuableState" />
    <gl-badge
      v-if="isHiddenBySaml"
      variant="warning"
      icon="eye-slash"
      :aria-label="$options.i18n.hiddenTodoBadgeText"
      class="gl-shrink-0"
    >
      {{ $options.i18n.hiddenTodoBadgeText }}
    </gl-badge>
    <gl-icon v-if="icon" :name="icon" />
    <div class="gl-overflow-hidden gl-text-ellipsis">
      <span v-if="targetTitle" class="todo-target-title">{{ targetTitle }}</span>
      <span v-if="showSeparator">&middot;</span>
      <span>{{ parentPath }}</span>
      <span v-if="targetReference">{{ targetReference }}</span>
      <span v-else-if="!isHiddenBySaml">{{ $options.i18n.removed }}</span>
    </div>
  </div>
</template>
