<script>
import { GlButton, GlIcon, GlAvatar, GlTooltipDirective } from '@gitlab/ui';
import { sprintf, __ } from '~/locale';

export default {
  name: 'ExclusionsListItem',
  components: {
    GlButton,
    GlAvatar,
    GlIcon,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    exclusion: {
      type: Object,
      required: true,
    },
  },
  i18n: { remove: __('Remove exclusion') },
  computed: {
    deleteButtonLabel() {
      return sprintf(__('Remove exclusion for %{name}'), { name: this.exclusion.name });
    },
  },
};
</script>

<template>
  <div
    class="gl-display-flex gl-justify-content-space-between gl-p-4 gl-py-3 gl-pl-7 gl-border-b gl-align-items-center gl-gap-3"
  >
    <gl-icon :name="exclusion.icon" class="gl-text-secondary" />
    <gl-avatar
      :alt="exclusion.name"
      :entity-name="exclusion.name"
      :size="32"
      :src="exclusion.avatarUrl"
      shape="rect"
      fallback-on-error
    />
    <span class="gl-display-flex gl-flex-direction-column gl-flex-grow-1">
      <span class="gl-font-bold">{{ exclusion.name }}</span>
    </span>

    <gl-button
      v-gl-tooltip
      icon="remove"
      :title="$options.i18n.remove"
      :aria-label="deleteButtonLabel"
      category="tertiary"
      @click="() => $emit('remove')"
    />
  </div>
</template>
