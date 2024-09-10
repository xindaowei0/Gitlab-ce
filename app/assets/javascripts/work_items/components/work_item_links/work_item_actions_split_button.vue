<script>
import { GlDisclosureDropdown, GlIcon, GlPopover, GlLink } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { __ } from '~/locale';

export default {
  infoPath: helpPagePath('/user/group/epics/manage_epics.html#multi-level-child-epics'),
  i18n: {
    depthLimitText: __(
      'You cannot add another child epic. You’ve reached the maximum number of nested levels.',
    ),
  },
  components: {
    GlDisclosureDropdown,
    GlIcon,
    GlPopover,
    GlLink,
  },
  props: {
    actions: {
      type: Array,
      required: true,
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    :toggle-text="__('Add')"
    size="small"
    placement="bottom-end"
    :items="actions"
  >
    <template #group-label="{ group }">
      <span class="gl-flex gl-items-center gl-justify-between gl-pr-4">
        {{ group.name }}
        <span v-if="group.atDepthLimit" ref="info">
          <gl-icon name="question-o" class="gl-cursor-help gl-text-blue-500" />
        </span>
        <gl-popover triggers="hover focus" :target="() => $refs.info">
          {{ $options.i18n.depthLimitText }}
          <gl-link :href="$options.infoPath" data-testid="help-link">
            {{ __('Learn more.') }}
          </gl-link>
        </gl-popover>
      </span>
    </template>
  </gl-disclosure-dropdown>
</template>
