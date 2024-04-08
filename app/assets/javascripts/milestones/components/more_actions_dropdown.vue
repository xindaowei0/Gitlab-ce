<script>
import {
  GlButton,
  GlDisclosureDropdownItem,
  GlDisclosureDropdownGroup,
  GlDisclosureDropdown,
  GlIcon,
  GlTooltipDirective,
} from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import PromoteMilestoneModal from '~/milestones/components/promote_milestone_modal.vue';
import DeleteMilestoneModal from '~/milestones/components/delete_milestone_modal.vue';

export default {
  components: {
    GlButton,
    GlDisclosureDropdownItem,
    GlDisclosureDropdownGroup,
    GlDisclosureDropdown,
    GlIcon,
    PromoteMilestoneModal,
    DeleteMilestoneModal,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: [
    'id',
    'title',
    'isActive',
    'milestoneUrl',
    'editUrl',
    'closeUrl',
    'reopenUrl',
    'promoteUrl',
    'groupName',
    'issueCount',
    'mergeRequestCount',
  ],
  data() {
    return {
      isDropdownVisible: false,
      isPromotionModalVisible: false,
      isDeleteModalVisible: false,
      isPromoteItemDisabled: true,
    };
  },
  computed: {
    namespaceType() {
      return this.isGroup ? WORKSPACE_GROUP : WORKSPACE_PROJECT;
    },
    hasUrl() {
      return this.editUrl || this.closeUrl || this.reopenUrl || this.promoteUrl;
    },
    editItem() {
      return {
        text: this.$options.i18n.edit,
        href: this.editUrl,
      };
    },
    promoteItem() {
      return {
        text: this.$options.i18n.promote,
        extraAttrs: {
          disabled: this.isPromoteItemDisabled,
          'data-url': this.milestoneUrl,
          'data-milestone-title': this.title,
          'data-group-name': this.groupName,
          class: 'js-promote-project-milestone-button',
        },
      };
    },
    closeItem() {
      return {
        text: this.$options.i18n.close,
        href: this.closeUrl,
        extraAttrs: {
          class: 'gl-sm-display-none!',
          'data-method': 'put',
          rel: 'nofollow',
        },
      };
    },
    reopenItem() {
      return {
        text: this.$options.i18n.reopen,
        href: this.reopenUrl,
        extraAttrs: {
          'data-method': 'put',
          rel: 'nofollow',
        },
      };
    },
    deleteItem() {
      return {
        text: this.$options.i18n.delete,
        extraAttrs: {
          class: 'gl-text-red-500!',
        },
      };
    },
    showDropdownTooltip() {
      return !this.isDropdownVisible ? this.$options.i18n.actionsLabel : '';
    },
  },
  methods: {
    showDropdown() {
      this.isDropdownVisible = true;
    },
    hideDropdown() {
      this.isDropdownVisible = false;
    },
    setDeleteModalVisibility(visibility = false) {
      this.isDeleteModalVisible = visibility;
    },
    promoteItemAction() {
      this.isPromoteItemDisabled = true;
    },
  },
  primaryAction: {
    text: s__('Milestones|Promote Milestone'),
    attributes: { variant: 'confirm' },
  },
  cancelAction: {
    text: __('Cancel'),
    attributes: {},
  },
  i18n: {
    actionsLabel: s__('Milestone|Milestone actions'),
    close: __('Close'),
    delete: __('Delete'),
    edit: __('Edit'),
    promote: __('Promote'),
    reopen: __('Reopen'),
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    v-gl-tooltip="showDropdownTooltip"
    category="tertiary"
    icon="ellipsis_v"
    placement="right"
    no-caret
    :toggle-text="$options.i18n.actionsLabel"
    text-sr-only
    data-testid="groups-projects-more-actions-dropdown"
    class="gl-relative gl-w-full gl-sm-w-auto"
    @shown="showDropdown"
    @hidden="hideDropdown"
  >
    <template #toggle>
      <div class="gl-min-h-7">
        <gl-button
          class="gl-md-display-none! gl-new-dropdown-toggle gl-absolute gl-top-0 gl-left-0 gl-w-full gl-sm-w-auto"
          button-text-classes="gl-w-full"
          category="secondary"
          :aria-label="$options.i18n.actionsLabel"
          :title="$options.i18n.actionsLabel"
        >
          <span class="gl-new-dropdown-button-text">{{ $options.i18n.actionsLabel }}</span>
          <gl-icon class="dropdown-chevron" name="chevron-down" />
        </gl-button>
        <gl-button
          ref="moreActionsDropdown"
          class="gl-display-none gl-md-display-flex! gl-new-dropdown-toggle gl-new-dropdown-icon-only gl-new-dropdown-toggle-no-caret"
          category="tertiary"
          icon="ellipsis_v"
          :aria-label="$options.i18n.actionsLabel"
          :title="$options.i18n.actionsLabel"
        />
      </div>
    </template>

    <gl-disclosure-dropdown-item v-if="editUrl" :item="editItem" />
    <gl-disclosure-dropdown-item
      v-if="promoteUrl"
      :item="promoteItem"
      @action="promoteItemAction"
    />
    <gl-disclosure-dropdown-item v-if="isActive" :item="closeItem" />
    <gl-disclosure-dropdown-item v-else :item="reopenItem" />
    <gl-disclosure-dropdown-group bordered>
      <gl-disclosure-dropdown-item :item="deleteItem" @action="setDeleteModalVisibility(true)" />
    </gl-disclosure-dropdown-group>

    <promote-milestone-modal />

    <delete-milestone-modal
      :visible="isDeleteModalVisible"
      :issue-count="issueCount"
      :merge-request-count="mergeRequestCount"
      :milestone-id="id"
      :milestone-title="title"
      :milestone-url="milestoneUrl"
      @deleteModalVisible="setDeleteModalVisibility"
    />
  </gl-disclosure-dropdown>
</template>
