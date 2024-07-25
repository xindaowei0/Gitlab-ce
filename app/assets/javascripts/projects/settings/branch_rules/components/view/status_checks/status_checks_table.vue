<script>
import { GlButton } from '@gitlab/ui';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { I18N } from '../constants';

export default {
  name: 'StatusChecksTable',
  i18n: I18N,
  components: {
    CrudComponent,
    GlButton,
  },
  props: {
    statusChecks: {
      type: Array,
      required: true,
    },
  },
};
</script>

<template>
  <crud-component
    :title="$options.i18n.statusChecksTitle"
    icon="check-circle"
    :count="statusChecks.length"
    class="gl-mt-3"
  >
    <template #actions>
      <gl-button size="small" data-testid="add-status-check-button" @click="$emit('add')">
        {{ $options.i18n.addStatusCheck }}
      </gl-button>
    </template>

    <div
      v-for="statusCheck in statusChecks"
      :key="statusCheck.id"
      class="gl-mb-4 gl-flex gl-items-center gl-gap-5 gl-border-t-1 gl-border-gray-100"
    >
      <div class="gl-flex-1">
        <p class="gl-mt-0 gl-mb-0">{{ statusCheck.name }}</p>
        <p class="gl-mt-0 gl-mb-0 gl-text-gray-500">{{ statusCheck.externalUrl }}</p>
      </div>
      <div>
        <gl-button
          v-gl-tooltip
          category="tertiary"
          icon="pencil"
          :title="$options.i18n.editButton"
          :aria-label="$options.i18n.editButton"
          data-testid="edit-btn"
          @click="$emit('edit', item)"
        />
        <gl-button
          v-gl-tooltip
          category="tertiary"
          icon="remove"
          class="gl-ml-2"
          :title="$options.i18n.deleteButton"
          :aria-label="$options.i18n.deleteButton"
          data-testid="delete-btn"
        />
      </div>
    </div>
  </crud-component>
</template>
