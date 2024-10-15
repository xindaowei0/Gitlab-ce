<script>
import {
  GlPopover,
  GlLoadingIcon,
  GlTooltipDirective,
  GlLink,
  GlAvatarsInline,
  GlAvatar,
  GlAvatarLink,
} from '@gitlab/ui';
import { n__, s__, sprintf } from '~/locale';
import { WORK_ITEM_TYPE_VALUE_ISSUE } from '~/work_items/constants';
import WorkItemTypeIcon from '~/work_items/components/work_item_type_icon.vue';
import IssueMilestone from '~/issuable/components/issue_milestone.vue';
import IssueDueDate from '~/boards/components/issue_due_date.vue';

const defaultDisplayLimit = 3;

export default {
  components: {
    GlAvatar,
    GlAvatarLink,
    GlAvatarsInline,
    GlPopover,
    GlLoadingIcon,
    GlLink,
    WorkItemTypeIcon,
    IssueDueDate,
    IssueMilestone,
    IssueWeight: () => import('ee_component/issues/components/issue_weight.vue'),
    IssueIteration: () => import('ee_component/boards/components/issue_iteration.vue'),
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: ['isEpicBoard'],
  props: {
    linkedIssuables: {
      type: Array,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
    target: {
      type: String,
      required: true,
    },
    itemType: {
      type: String,
      required: true,
    },
    itemWebUrl: {
      type: String,
      required: true,
    },
    loading: {
      type: Boolean,
      default: false,
      required: false,
    },
  },
  defaultDisplayLimit: 3,
  assigneesDisplayLimit: 3,
  computed: {
    atLinkedItemsDisplayLimit() {
      return this.linkedIssuables.length > defaultDisplayLimit;
    },
    displayedIssuablesCount() {
      return this.atLinkedItemsDisplayLimit
        ? this.linkedIssuables.length - defaultDisplayLimit
        : this.linkedIssuables.length;
    },
    moreItemsText() {
      return n__('Boards|+%d more item', 'Boards|+%d more items', this.displayedIssuablesCount);
    },
    linkedIssuablesToDisplay() {
      return this.linkedIssuables.slice(0, defaultDisplayLimit);
    },
    moreItemsLink() {
      return `${this.itemWebUrl}#${this.itemType === WORK_ITEM_TYPE_VALUE_ISSUE ? 'related-issues' : 'linkeditems'}`;
    },
  },
  methods: {
    itemId(iid) {
      if (iid) {
        const itemPrefix = this.isEpicBoard ? '&' : '#';
        return `${itemPrefix}${iid}`;
      }
      return false;
    },
    assigneesCollapsedTooltip(assignees) {
      if (assignees.length > this.$options.assigneesDisplayLimit) {
        return sprintf(s__('Boards|%{count} more assignees'), {
          count: assignees.length - this.$options.assigneesDisplayLimit,
        });
      }
      return '';
    },
  },
};
</script>

<template>
  <gl-popover
    :target="target"
    placement="top"
    triggers="hover focus"
    :css-classes="['gl-max-w-sm']"
  >
    <template #title>
      <span class="gl-text-sm gl-text-secondary">{{ title }}</span>
    </template>
    <gl-loading-icon v-if="loading" size="sm" />

    <template v-else>
      <ul
        class="gl-mb-0 gl-flex gl-list-none gl-flex-col gl-gap-3 gl-p-0"
        :class="{ 'gl-mb-3': atLinkedItemsDisplayLimit }"
      >
        <li v-for="issuable in linkedIssuablesToDisplay" :key="issuable.id">
          <work-item-type-icon
            :show-tooltip-on-hover="true"
            class="gl-mr-1 gl-cursor-help"
            color-class="gl-text-secondary"
            :work-item-type="issuable.type"
          />
          <gl-link
            :href="issuable.webUrl"
            class="gl-link gl-hyphens-auto gl-break-words gl-text-base gl-font-semibold gl-text-primary hover:gl-text-gray-900"
            @click.exact="$emit('click', $event)"
            @mouseover="$emit('mouseover')"
            @mouseout="$emit('mouseout')"
          >
            {{ issuable.title }}
          </gl-link>
          <div
            class="shrink-0 gl-mt-1 gl-flex gl-w-fit gl-flex-wrap gl-items-center gl-gap-x-3 gl-gap-y-2 gl-text-sm gl-text-secondary"
          >
            <span
              v-gl-tooltip
              :title="issuable.referencePath"
              data-placement="bottom"
              class="board-item-path gl-cursor-help gl-truncate"
            >
              {{ itemId(issuable.iid) }}
            </span>
            <issue-weight v-if="issuable.weight" :weight="issuable.weight" class="!gl-mr-0" />
            <issue-milestone
              v-if="issuable.milestone"
              data-testid="issuable-milestone"
              :milestone="issuable.milestone"
              class="gl-inline-flex gl-max-w-15 gl-cursor-help gl-items-center gl-align-bottom gl-text-sm gl-text-gray-500"
            />
            <issue-iteration
              v-if="issuable.iteration"
              :iteration="issuable.iteration"
              data-testid="issue-iteration"
            />
            <issue-due-date
              v-if="issuable.dueDate"
              :date="issuable.dueDate"
              :closed="Boolean(issuable.closedAt)"
            />
            <gl-avatars-inline
              v-if="issuable.assignees.nodes.length > 0"
              collapsed
              :avatars="issuable.assignees.nodes"
              :max-visible="$options.assigneesDisplayLimit"
              :avatar-size="16"
              badge-tooltip-prop="name"
              :badge-sr-only-text="assigneesCollapsedTooltip(issuable.assignees.nodes)"
            >
              <template #avatar="{ avatar }">
                <gl-avatar-link v-gl-tooltip :href="avatar.webUrl" :title="avatar.name">
                  <gl-avatar :alt="avatar.name" :src="avatar.avatarUrl" :size="16" />
                </gl-avatar-link>
              </template>
            </gl-avatars-inline>
          </div>
        </li>
      </ul>
      <gl-link
        v-if="atLinkedItemsDisplayLimit"
        data-testid="more-related-items-link"
        :href="moreItemsLink"
        class="gl-mt-3 gl-text-sm !gl-text-blue-500"
        >{{ moreItemsText }}</gl-link
      >
    </template>
  </gl-popover>
</template>
