<script>
import { GlTooltipDirective, GlDisclosureDropdown } from '@gitlab/ui';
import { COMMON_STR } from '../constants';
import eventHub from '../event_hub';

const { LEAVE_BTN_TITLE, EDIT_BTN_TITLE, REMOVE_BTN_TITLE, OPTIONS_DROPDOWN_TITLE } = COMMON_STR;

export default {
  components: {
    GlDisclosureDropdown,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    parentGroup: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    group: {
      type: Object,
      required: true,
    },
    action: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    removeButtonHref() {
      return `${this.group.editPath}#js-remove-group-form`;
    },
    dropdownItems() {
      const items = [];

      if (this.group.canEdit) {
        items.push({
          text: this.$options.i18n.editBtnTitle,
          href: this.group.editPath,
          extraAttrs: {
            'data-testid': `edit-group-${this.group.id}-btn`,
          },
        });
      }

      if (this.group.canLeave || this.group.canRemove) {
        const subGroupItems = { items: [] };

        if (this.group.canLeave) {
          subGroupItems.items.push({
            text: this.$options.i18n.leaveBtnTitle,
            action: this.onLeaveGroup,
            extraAttrs: {
              class: 'gl-text-red-500!',
              'data-testid': `leave-group-${this.group.id}-btn`,
            },
          });
        }

        if (this.group.canRemove) {
          subGroupItems.items.push({
            text: this.$options.i18n.removeBtnTitle,
            href: this.removeButtonHref,
            extraAttrs: {
              class: 'gl-text-red-500!',
              'data-testid': `remove-group-${this.group.id}-btn`,
            },
          });
        }
        items.push(subGroupItems);
      }

      return items;
    },
  },
  methods: {
    onLeaveGroup() {
      eventHub.$emit(`${this.action}showLeaveGroupModal`, this.group, this.parentGroup);
    },
  },
  i18n: {
    leaveBtnTitle: LEAVE_BTN_TITLE,
    editBtnTitle: EDIT_BTN_TITLE,
    removeBtnTitle: REMOVE_BTN_TITLE,
    optionsDropdownTitle: OPTIONS_DROPDOWN_TITLE,
  },
};
</script>

<template>
  <div class="gl-display-flex gl-justify-content-end gl-ml-5" @click.stop>
    <gl-disclosure-dropdown
      v-gl-tooltip.hover.focus="$options.i18n.optionsDropdownTitle"
      icon="ellipsis_v"
      category="tertiary"
      no-caret
      :items="dropdownItems"
      :data-testid="`group-${group.id}-dropdown-button`"
      :data-qa-group-id="group.id"
    />
  </div>
</template>
