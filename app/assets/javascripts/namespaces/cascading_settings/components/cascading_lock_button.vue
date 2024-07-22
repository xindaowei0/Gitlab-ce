<script>
import { GlButton } from '@gitlab/ui';
import { uniqueId } from 'lodash';
import { s__ } from '~/locale';
import LockTooltip from './lock_tooltip.vue';

export default {
  name: 'CascadingLockButton',
  i18n: {
    lockButtonLabel: s__('CascadingSettings|Lock tooltip button'),
  },
  components: {
    GlButton,
    LockTooltip,
  },
  props: {
    ancestorNamespace: {
      type: Object,
      required: false,
      default: null,
      validator: (value) => Boolean(value?.path) && Boolean(value?.fullName),
    },
    isLockedByApplicationSettings: {
      type: Boolean,
      required: true,
    },
    isLockedByGroupAncestor: {
      type: Boolean,
      required: true,
    },
  },
  refName: uniqueId('cascading-lock-btn-'),
};
</script>

<template>
  <div class="gl-flex!">
    <gl-button
      :ref="$options.refName"
      icon="lock"
      size="small"
      category="primary"
      :aria-label="$options.i18n.lockButtonLabel"
      class="gl-top-3 gl-right-0 !gl-p-1 !gl-bg-transparent gl-cursor-default shadow-none"
    />
    <lock-tooltip
      :ancestor-namespace="ancestorNamespace"
      :is-locked-by-admin="isLockedByApplicationSettings"
      :is-locked-by-group-ancestor="isLockedByGroupAncestor"
      :ref-name="$options.refName"
    />
  </div>
</template>
