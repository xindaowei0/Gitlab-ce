<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { I18N } from '../constants';

export default {
  name: 'StatusChecksTable',
  i18n: I18N,
  components: {
    CrudComponent,
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    statusChecks: {
      type: Array,
      required: false,
      default: () => [],
    },
  },
};
</script>

<template>
  <crud-component
    :title="$options.i18n.statusChecksTitle"
    icon="check-circle"
    :count="statusChecks.length"
  >
    <template #actions>
      <gl-button size="small" data-testid="add-btn" @click="$emit('open')">
        {{ $options.i18n.addStatusCheck }}
      </gl-button>
    </template>
    <p
      v-if="!statusChecks.length"
      class="gl-text-secondary gl-break-words"
      data-testid="status-check-empty-state"
    >
      {{ $options.i18n.statusChecksEmptyState }}
    </p>

    <div
      v-for="statusCheck in statusChecks"
      :key="statusCheck.id"
      class="gl-mb-4 gl-flex gl-items-center gl-gap-5 gl-border-t-1 gl-border-gray-100"
    >
      <div class="gl-flex-1">
        <p class="gl-my-0">{{ statusCheck.name }}</p>
        <p class="gl-my-0 gl-text-secondary">{{ statusCheck.externalUrl }}</p>
      </div>
      <div class="gl-flex gl-gap-2">
        <gl-button
          category="tertiary"
          icon="pencil"
          data-testid="edit-btn"
          :title="$options.i18n.editButton"
          :aria-label="$options.i18n.editButton"
          @click="$emit('open', statusCheck)"
        />
        <gl-button
          category="tertiary"
          icon="remove"
          :title="$options.i18n.deleteButton"
          :aria-label="$options.i18n.deleteButton"
        />
      </div>
    </div>
  </crud-component>
</template>
