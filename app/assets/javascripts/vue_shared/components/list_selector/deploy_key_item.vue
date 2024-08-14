<script>
import { GlButton, GlIcon, GlTooltipDirective } from '@gitlab/ui';
import { sprintf, __ } from '~/locale';

export default {
  name: 'DeployKeyItem',
  components: { GlButton, GlIcon },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    data: {
      type: Object,
      required: true,
    },
    canDelete: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    const { title, user, id } = this.data.deployKey;
    return {
      deleteButtonLabel: sprintf(__('Delete %{name}'), { name: title }),
      title,
      user,
      id,
    };
  },
};
</script>

<template>
  <span
    class="gl-flex gl-items-center gl-gap-3"
    data-testid="deploy-key-wrapper"
    @click="$emit('select', id)"
  >
    <gl-icon name="key" />
    <span class="gl-flex gl-grow gl-flex-col">
      <span class="gl-font-bold">{{ title }}</span>
      <span class="gl-text-gray-600">@{{ user.name }}</span>
    </span>

    <gl-button
      v-if="canDelete"
      v-gl-tooltip="deleteButtonLabel"
      icon="remove"
      :aria-label="deleteButtonLabel"
      category="tertiary"
      @click.stop="$emit('delete', id)"
    />
  </span>
</template>
