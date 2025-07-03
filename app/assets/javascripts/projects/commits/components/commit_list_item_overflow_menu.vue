<script>
import { GlDisclosureDropdown, GlDisclosureDropdownItem, GlIcon } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'CommitItemOverflowMenu',
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlIcon,
  },
  props: {
    commit: {
      type: Object,
      required: true,
    },
  },
  computed: {
    dropdownItems() {
      return [
        {
          text: __('View commit details'),
          icon: 'commit',
          href: this.commit.webPath,
          extraAttrs: {
            'data-testid': 'view-details',
          },
        },
        {
          text: __('Copy commit SHA'),
          icon: 'copy-to-clipboard',
          extraAttrs: {
            'data-testid': 'copy-sha',
            'data-clipboard-text': this.commit.sha,
          },
        },
        {
          text: __('Browse files at this commit'),
          icon: 'folder-open',
          href: this.commit.webUrl,
          extraAttrs: {
            'data-testid': 'browse-files',
          },
        },
      ];
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    v-gl-tooltip.top.viewport="__('Actions')"
    icon="ellipsis_v"
    :toggle-text="__('Commit actions')"
    text-sr-only
    no-caret
    class="gl-mr-0"
    category="tertiary"
  >
    <gl-disclosure-dropdown-item v-for="item in dropdownItems" :key="item.id" :item="item">
      <template #list-item>
        <div class="gl-align-items-center gl-flex gl-gap-3">
          <gl-icon :name="item.icon" />
          <span>{{ item.text }}</span>
        </div>
      </template>
    </gl-disclosure-dropdown-item>
  </gl-disclosure-dropdown>
</template>
