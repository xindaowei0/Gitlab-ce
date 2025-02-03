<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { TABS_INDICES } from '~/todos/constants';

export default {
  components: {
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    ids: {
      type: Array,
      required: true,
    },
    tab: {
      type: Number,
      required: true,
    },
  },
  computed: {
    showResolve() {
      return this.tab === TABS_INDICES.pending || this.tab === TABS_INDICES.snoozed;
    },
    showRestore() {
      return this.tab === TABS_INDICES.done;
    },
    showSnooze() {
      return this.tab === TABS_INDICES.pending;
    },
    showUnsnooze() {
      return this.tab === TABS_INDICES.snoozed;
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-grow gl-flex-row gl-items-baseline gl-justify-between gl-gap-1">
    <span data-testid="selected-count">
      <strong>{{ ids.length }}</strong>
      {{ __('selected') }}
    </span>
    <div>
      <gl-button
        v-if="showSnooze"
        v-gl-tooltip
        data-testid="bulk-action-snooze"
        icon="clock"
        :title="s__('Todos|Snooze selected items')"
      />
      <gl-button
        v-if="showUnsnooze"
        v-gl-tooltip
        data-testid="bulk-action-unsnooze"
        icon="time-out"
        :title="s__('Todos|Unsnooze selected items')"
      />
      <gl-button
        v-if="showResolve"
        v-gl-tooltip
        data-testid="bulk-action-resolve"
        icon="check"
        :title="s__('Todos|Mark selected items as done')"
      />
      <gl-button
        v-if="showRestore"
        v-gl-tooltip
        data-testid="bulk-action-restore"
        icon="redo"
        :title="s__('Todos|Mark selected items as pending')"
      />
    </div>
  </div>
</template>
