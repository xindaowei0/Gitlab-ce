<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlTooltipDirective,
  GlIcon,
} from '@gitlab/ui';
import { __ } from '~/locale';
import CommitFilteredSearch from './commit_filtered_search.vue';

export default {
  name: 'CommitHeader',
  components: {
    CommitFilteredSearch,
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlIcon,
  },
  directives: {
    GlTooltipDirective,
  },
  inject: ['browseFilesPath', 'commitsFeedPath'],
  computed: {
    dropdownItems() {
      return [
        {
          text: __('Browse files'),
          icon: 'folder-open',
          href: this.browseFilesPath,
          extraAttrs: {
            'data-testid': 'browse-files-link',
          },
        },
        {
          text: __('Commits feed'),
          icon: 'rss',
          href: this.commitsFeedPath,
          extraAttrs: {
            'data-testid': 'commits-feed-link',
          },
        },
      ];
    },
  },
};
</script>

<template>
  <div>
    <div class="gl-flex gl-items-center gl-justify-between">
      <h1 class="gl-text-size-h1">{{ __('Commits') }}</h1>
      <gl-disclosure-dropdown
        v-gl-tooltip-directive.hover="__('Actions')"
        no-caret
        icon="ellipsis_v"
        :toggle-text="__('Actions')"
        text-sr-only
        category="tertiary"
        placement="bottom-end"
      >
        <gl-disclosure-dropdown-item
          v-for="item in dropdownItems"
          :key="item.text"
          :item="item"
          v-bind="item.extraAttrs"
        >
          <template #list-item>
            <gl-icon :name="item.icon" class="gl-mr-2" variant="subtle" />
            {{ item.text }}
          </template>
        </gl-disclosure-dropdown-item>
      </gl-disclosure-dropdown>
    </div>
    <commit-filtered-search class="gl-mt-5" @filter="$emit('filter', $event)" />
  </div>
</template>
