<script>
import { GlBadge } from '@gitlab/ui';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { __, sprintf } from '~/locale';

export default {
  components: {
    GlBadge,
    CrudComponent,
  },
  props: {
    id: {
      type: String,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
    count: {
      type: Number,
      required: false,
      default: null,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      open: true,
    };
  },
  computed: {
    toggleButtonLabel() {
      return sprintf(
        this.hasCount
          ? __('Collapse %{section} merge requests')
          : __('Expand %{section} merge requests'),
        {
          section: this.title.toLowerCase(),
        },
      );
    },
    emptyStateMessage() {
      switch (this.id) {
        case 'returned_to_you':
          return __('There are currently no Merge requests returned to you 🎉.');
        case 'reviews_requested':
          return __('There are currently no Merge requests reviews requested.');
        case 'assigned_to_you':
          return __('There are currently no Merge requests assigned to you.');
        case 'waikting_for_others':
          return __('There are currently no Merge requests waiting for others.');
        case 'approved_by_you':
          return __('There are currently no Merge requests approved by you.');
        case 'approved_by_others':
          return __('There are currently no Merge requests approved by others.');
        case 'merged_recently':
          return __('There are no recently merged Merge requests.');
        default:
          return __('No Merge requests match this filter.');
      }
    },
  },
  watch: {
    count: {
      handler(newVal) {
        this.open = newVal > 0;
      },
      immediate: true,
    },
  },
};
</script>

<template>
  <crud-component :is-loading="loading" is-collapsible :toggle-aria-label="toggleButtonLabel">
    <template #title>
      {{ title }}
      <gl-badge v-if="!loading || count" variant="neutral" size="sm">{{ count }}</gl-badge>
    </template>

    <template v-if="open" #default>
      <slot></slot>
    </template>
    <template v-else #empty>
      {{ emptyStateMessage }}
    </template>

    <template v-if="open" #pagination>
      <slot name="pagination"></slot>
    </template>
  </crud-component>
</template>
