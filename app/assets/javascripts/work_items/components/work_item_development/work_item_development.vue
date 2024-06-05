<script>
import { GlLoadingIcon, GlIcon, GlButton, GlModalDirective, GlTooltipDirective } from '@gitlab/ui';

import { s__ } from '~/locale';
import { helpPagePath } from '~/helpers/help_page_helper';

import groupWorkItemByIidQuery from '~/work_items/graphql/group_work_item_by_iid.query.graphql';
import workItemByIidQuery from '~/work_items/graphql/work_item_by_iid.query.graphql';
import { WIDGET_TYPE_DEVELOPMENT } from '~/work_items/constants';

import WorkItemDevelopmentRelationshipList from './work_item_development_relationship_list.vue';

export default {
  helpPath: helpPagePath('/user/okrs.md#linked-items-in-okrs'),
  components: {
    GlLoadingIcon,
    GlIcon,
    GlButton,
    WorkItemDevelopmentRelationshipList,
  },
  directives: {
    GlModal: GlModalDirective,
    GlTooltip: GlTooltipDirective,
  },
  inject: ['isGroup'],
  props: {
    canUpdate: {
      type: Boolean,
      required: false,
      default: false,
    },
    workItemId: {
      type: String,
      required: false,
      default: null,
    },
    workItemIid: {
      type: String,
      required: true,
    },
    workItemFullPath: {
      type: String,
      required: true,
    },
    workItemType: {
      type: String,
      required: false,
      default: null,
    },
  },
  apollo: {
    workItem: {
      query() {
        return this.isGroup ? groupWorkItemByIidQuery : workItemByIidQuery;
      },
      variables() {
        return {
          fullPath: this.workItemFullPath,
          iid: this.workItemIid,
        };
      },
      update(data) {
        const workItem = data.workspace?.workItem;

        if (workItem && workItem.widgets) {
          return workItem.widgets.find((widget) => widget.type === WIDGET_TYPE_DEVELOPMENT) || {};
        }
        return {};
      },
      skip() {
        return !this.workItemIid;
      },
      error(e) {
        this.error = e.message || this.$options.i18n.fetchError;
      },
    },
  },
  data() {
    return {
      error: '',
    };
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.workItem.loading;
    },
    linkedMergeRequests() {
      return this.workItem?.closingMergeRequests?.nodes || [];
    },
    linkedMergeRequestsLength() {
      return this.linkedMergeRequests.length;
    },
    isEmptyRelatedWorkItems() {
      return !this.error && this.linkedMergeRequests.length === 0;
    },
  },
  createMRModalId: 'create-merge-request-modal',
  i18n: {
    development: s__('WorkItem|Development'),
    fetchError: s__('WorkItem|Something went wrong when fetching items. Please refresh this page.'),
    createMergeRequest: s__('WorkItem|Create merge request'),
    createBranch: s__('WorkItem|Create branch'),
  },
};
</script>
<template>
  <div>
    <div class="gl-flex gl-items-center gl-gap-3 gl-justify-between">
      <!-- hide header when editing, since we then have a form label. Keep it reachable for screenreader nav  -->
      <h3 class="gl-mb-0! gl-heading-5">
        {{ $options.i18n.development }}
      </h3>
      <gl-button
        v-if="canUpdate"
        v-gl-modal="$options.createMRModalId"
        v-gl-tooltip.top
        category="tertiary"
        size="small"
        :title="__('Add branch or merge request')"
        :aria-label="__('Add branch or merge request')"
      >
        <gl-icon name="plus" class="gl-text-gray-900!" />
      </gl-button>
    </div>
    <gl-loading-icon v-if="isLoading" color="dark" class="gl-my-2" />
    <div v-if="isEmptyRelatedWorkItems" data-testid="links-empty">
      <span v-if="!canUpdate" class="gl-text-secondary">{{ __('None') }}</span>
      <template v-else>
        <gl-button
          category="secondary"
          size="small"
          :title="$options.i18n.createMergeRequest"
          :aria-label="$options.i18n.createMergeRequest"
          >{{ $options.i18n.createMergeRequest }}</gl-button
        >
        <gl-button
          category="tertiary"
          size="small"
          :title="$options.i18n.createBranch"
          :aria-label="$options.i18n.createBranch"
          >{{ $options.i18n.createBranch }}</gl-button
        >
      </template>
    </div>
    <div v-else>
      <work-item-development-relationship-list :work-item-dev-widget="workItem" />
    </div>
  </div>
</template>
