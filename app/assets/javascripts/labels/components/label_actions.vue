<script>
import { GlDisclosureDropdown, GlDisclosureDropdownItem, GlTooltipDirective } from '@gitlab/ui';
import { __ } from '~/locale';
import eventHub, {
  EVENT_OPEN_DELETE_LABEL_MODAL,
  EVENT_OPEN_PROMOTE_LABEL_MODAL,
} from '../event_hub';

export default {
  name: 'LabelActions',
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    labelId: {
      type: String,
      required: true,
    },
    labelName: {
      type: String,
      required: true,
    },
    labelColor: {
      type: String,
      required: true,
    },
    labelTextColor: {
      type: String,
      required: true,
    },
    subjectName: {
      type: String,
      required: false,
      default: '',
    },
    editPath: {
      type: String,
      required: true,
    },
    promotePath: {
      type: String,
      required: false,
      default: '',
    },
    groupName: {
      type: String,
      required: false,
      default: '',
    },
    destroyPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      isTooltipVisible: true,
    };
  },
  computed: {
    tooltipTitle() {
      return this.isTooltipVisible ? this.$options.labelActions : '';
    },
    editItem() {
      return {
        text: this.$options.i18n.edit,
        href: this.editPath,
      };
    },
    promoteItem() {
      return {
        text: this.$options.i18n.promoteToGroup,
        action: this.onPromote,
        extraAttrs: {
          'data-testid': 'promote-label-action',
        },
      };
    },
    deleteItem() {
      return {
        text: this.$options.i18n.delete,
        action: this.onDelete,
        extraAttrs: {
          class: 'gl-text-red-500!',
          'data-testid': `delete-label-action`,
        },
      };
    },
  },
  methods: {
    onShow() {
      this.isTooltipVisible = false;
    },
    onHide() {
      this.isTooltipVisible = true;
    },
    onDelete() {
      eventHub.$emit(EVENT_OPEN_DELETE_LABEL_MODAL, {
        labelId: this.labelId,
        labelName: this.labelName,
        subjectName: this.subjectName,
        destroyPath: this.destroyPath,
      });
    },
    onPromote() {
      eventHub.$emit(EVENT_OPEN_PROMOTE_LABEL_MODAL, {
        labelTitle: this.labelName,
        labelColor: this.labelColor,
        labelTextColor: this.labelTextColor,
        url: this.promotePath,
        groupName: this.groupName,
      });
    },
  },
  i18n: {
    edit: __('Edit'),
    delete: __('Delete'),
    labelActions: __('Label actions'),
    labelActionsDropdown: __('Label actions dropdown'),
    promoteToGroup: __('Promote to group label'),
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    v-gl-tooltip="tooltipTitle"
    :title="$options.i18n.labelActions"
    :aria-label="$options.i18n.labelActionsDropdown"
    toggle-class="btn-sm"
    class="ml-2"
    icon="ellipsis_v"
    category="tertiary"
    data-testid="label-actions-dropdown-toggle"
    no-caret
    @shown="onShow"
    @hidden="onHide"
  >
    <gl-disclosure-dropdown-item :item="editItem" />
    <gl-disclosure-dropdown-item v-if="promotePath" :item="promoteItem" />
    <gl-disclosure-dropdown-item :item="deleteItem" />
  </gl-disclosure-dropdown>
</template>
