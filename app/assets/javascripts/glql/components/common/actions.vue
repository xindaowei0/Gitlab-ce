<script>
import { GlDisclosureDropdown, GlTooltip } from '@gitlab/ui';
import { identity, uniqueId } from 'lodash';
import { __ } from '~/locale';
import { eventHubByKey } from '../../utils/event_hub_factory';

export default {
  name: 'GlqlActions',
  components: {
    GlDisclosureDropdown,
    GlTooltip,
  },
  inject: ['queryKey'],
  props: {
    modalTitle: {
      type: String,
      required: false,
      default: '',
    },
    showCopyContents: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      eventHub: eventHubByKey(this.queryKey),
      toggleId: uniqueId('dropdown-toggle-btn-'),
      items: [
        {
          text: __('View source'),
          action: () =>
            this.eventHub.$emit('dropdownAction', 'viewSource', { title: this.modalTitle }),
        },
        {
          text: __('Copy source'),
          action: () => this.eventHub.$emit('dropdownAction', 'copySource'),
        },
        this.showCopyContents && {
          text: __('Copy contents as Markdown'),
          action: () => this.eventHub.$emit('dropdownAction', 'copyTableAsMarkdown'),
        },
      ].filter(identity),
    };
  },
};
</script>
<template>
  <div class="gl-inline-flex gl-self-start gl-align-middle">
    <gl-disclosure-dropdown
      :items="items"
      :toggle-id="toggleId"
      :no-caret="true"
      size="small"
      category="tertiary"
      icon="ellipsis_v"
      :toggle-text="__('GLQL view options')"
      text-sr-only
      placement="bottom-end"
      positioning-strategy="fixed"
    />
    <gl-tooltip :target="toggleId" placement="top">{{ __('GLQL view options') }}</gl-tooltip>
  </div>
</template>
