<script>
import { GlButton, GlModal, GlDisclosureDropdownItem } from '@gitlab/ui';
import { visitUrl } from '~/lib/utils/url_utility';
import { __, s__, sprintf } from '~/locale';
import { setNewWorkItemCache } from '~/work_items/graphql/cache_utils';
import { isWorkItemItemValidEnum } from '~/work_items/utils';
import {
  I18N_NEW_WORK_ITEM_BUTTON_LABEL,
  I18N_WORK_ITEM_CREATED,
  sprintfWorkItem,
  I18N_WORK_ITEM_ERROR_FETCHING_TYPES,
} from '../constants';
import namespaceWorkItemTypesQuery from '../graphql/namespace_work_item_types.query.graphql';
import CreateWorkItem from './create_work_item.vue';

export default {
  components: {
    CreateWorkItem,
    GlButton,
    GlModal,
    GlDisclosureDropdownItem,
  },
  inject: ['fullPath'],
  props: {
    description: {
      type: String,
      required: false,
      default: '',
    },
    hideButton: {
      type: Boolean,
      required: false,
      default: false,
    },
    isGroup: {
      type: Boolean,
      required: false,
      default: false,
    },
    parentId: {
      type: String,
      required: false,
      default: '',
    },
    showProjectSelector: {
      type: Boolean,
      required: false,
      default: false,
    },
    title: {
      type: String,
      required: false,
      default: '',
    },
    visible: {
      type: Boolean,
      required: false,
      default: false,
    },
    workItemTypeName: {
      type: String,
      required: false,
      default: null,
    },
    asDropdownItem: {
      type: Boolean,
      required: false,
      default: false,
    },
    relatedItem: {
      type: Object,
      required: false,
      validator: (i) => i.id && i.type && i.reference,
      default: null,
    },
  },
  data() {
    return {
      isCreateModalVisible: false,
      isCancelConfirmationModalVisible: false,
      shouldDiscardDraft: false,
      isFormEdited: false,
      workItemTypes: [],
    };
  },
  apollo: {
    workItemTypes: {
      query() {
        return namespaceWorkItemTypesQuery;
      },
      variables() {
        return {
          fullPath: this.fullPath,
          name: this.workItemTypeName,
        };
      },
      update(data) {
        return data.workspace?.workItemTypes?.nodes ?? [];
      },
      async result() {
        if (!this.workItemTypes || this.workItemTypes.length === 0) {
          return;
        }

        // We need a valid enum of fetching workItemTypes which otherwise causes issues in cache
        if (!isWorkItemItemValidEnum(this.workItemTypeName)) {
          return;
        }
        await setNewWorkItemCache(
          this.fullPath,
          this.workItemTypes[0]?.widgetDefinitions,
          this.workItemTypeName,
          this.workItemTypes[0]?.id,
          this.workItemTypes[0]?.iconName,
        );
      },
      error() {
        this.error = I18N_WORK_ITEM_ERROR_FETCHING_TYPES;
      },
    },
  },
  computed: {
    newWorkItemText() {
      return sprintfWorkItem(I18N_NEW_WORK_ITEM_BUTTON_LABEL, this.workItemTypeName);
    },
    workItemCreatedText() {
      return sprintfWorkItem(I18N_WORK_ITEM_CREATED, this.workItemTypeName);
    },
    dropdownItem() {
      return {
        text: this.newWorkItemText,
        action: this.toggleCreateModalVisibility(true),
      };
    },
    cancelConfirmationText() {
      return sprintf(s__('WorkItem|Are you sure you want to cancel this %{workItemType}?'), {
        workItemType: this.workItemTypeName.toLocaleLowerCase(),
      });
    },
  },
  watch: {
    visible: {
      immediate: true,
      handler(visible) {
        this.isCreateModalVisible = visible;
      },
    },
  },
  methods: {
    toggleCreateModalVisibility(value) {
      this.isCreateModalVisible = value;

      if (!value) {
        this.$emit('hideModal');
      }
    },
    toggleCancelConfirmationModalVisibility(value) {
      this.isCancelConfirmationModalVisible = value;
    },
    handleConfirmCancelation() {
      this.toggleCreateModalVisibility(false);
      this.toggleCancelConfirmationModalVisibility(true);
    },
    handleDiscardClick() {
      this.toggleCreateModalVisibility(false);
    },
    handleCancelConfirmationAction(decision) {
      if (decision === 'continueEditing') {
        this.shouldDiscardDraft = false;
        this.toggleCancelConfirmationModalVisibility(false);
        this.toggleCreateModalVisibility(true);
      } else {
        // trigger discard draft function on create work item component
        this.shouldDiscardDraft = true;
        this.toggleCancelConfirmationModalVisibility(false);
      }
    },
    handleIsFormEdited(value) {
      this.isFormEdited = value;
    },
    handleCreated(workItem) {
      this.$toast.show(this.workItemCreatedText, {
        action: {
          text: __('View details'),
          onClick: () => {
            if (
              !this.asDropdownItem &&
              this.$router &&
              this.$router.options.routes.some((route) => route.name === 'workItem')
            ) {
              this.$router.push({ name: 'workItem', params: { iid: workItem.iid } });
            } else {
              visitUrl(workItem.webUrl);
            }
          },
        },
      });
      this.$emit('workItemCreated', workItem);
      if (this.workItemTypes && this.workItemTypes[0]) {
        setNewWorkItemCache(
          this.fullPath,
          this.workItemTypes[0]?.widgetDefinitions,
          this.workItemTypeName,
          this.workItemTypes[0]?.id,
          this.workItemTypes[0]?.iconName,
        );
      }
      this.hideModal();
    },
  },
};
</script>

<template>
  <div>
    <template v-if="!hideButton">
      <gl-disclosure-dropdown-item v-if="asDropdownItem" :item="dropdownItem" />
      <gl-button
        v-else
        category="primary"
        variant="confirm"
        data-testid="new-epic-button"
        @click="toggleCreateModalVisibility(true)"
        >{{ newWorkItemText }}
      </gl-button>
    </template>
    <gl-modal
      modal-id="create-work-item-modal"
      modal-class="create-work-item-modal"
      :visible="isCreateModalVisible"
      :title="newWorkItemText"
      size="lg"
      hide-footer
      @hide="
        {
          isFormEdited ? handleConfirmCancelation() : toggleCreateModalVisibility(false);
        }
      "
    >
      <create-work-item
        :description="description"
        hide-form-title
        :is-group="isGroup"
        :is-modal="true"
        :parent-id="parentId"
        :show-project-selector="showProjectSelector"
        :title="title"
        :work-item-type-name="workItemTypeName"
        :related-item="relatedItem"
        :should-discard-draft="shouldDiscardDraft"
        :is-form-edited="isFormEdited"
        @formUpdated="handleIsFormEdited(true)"
        @confirmCancel="handleConfirmCancelation"
        @discard="handleDiscardClick"
        @workItemCreated="handleCreated"
      />
    </gl-modal>
    <gl-modal
      modal-id="create-work-item-cancel-confirmation-modal"
      modal-class="create-work-item-cancel-confirmation-modal"
      :visible="isCancelConfirmationModalVisible"
      :scrollable="false"
      no-close-on-esc
      no-close-on-backdrop
      hide-header
      hide-header-close
    >
      <p class="gl-mb-0 gl-mt-4">{{ cancelConfirmationText }}</p>

      <template #modal-footer>
        <gl-button type="button" @click="handleCancelConfirmationAction('continueEditing')">{{
          s__('WorkItem|Continue editing')
        }}</gl-button>
        <gl-button
          type="button"
          variant="confirm"
          @click="handleCancelConfirmationAction('discard')"
          >{{ s__('WorkItem|Discard changes') }}</gl-button
        >
      </template>
    </gl-modal>
  </div>
</template>
