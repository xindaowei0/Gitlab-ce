<script>
import { GlIcon } from '@gitlab/ui';

export default {
  components: { GlIcon },
};
</script>

<template>
  <div class="gl-flex gl-flex-col gl-gap-4">
    <section>
      <gl-icon name="admin" /> <span>{{ __('Admin area') }}</span>
      <div v-if="$scopedSlots.admin" class="gl-ml-5 gl-text-subtle">
        <slot name="admin"></slot>
      </div>
      <ul v-if="$scopedSlots['admin-list']" class="gl-mb-0 gl-ml-2 gl-pl-7 gl-text-subtle">
        <slot name="admin-list"></slot>
      </ul>
    </section>

    <section>
      <gl-icon name="group" /> <span>{{ __('Groups and projects') }}</span>
      <div v-if="$scopedSlots.group" class="gl-ml-5 gl-text-subtle">
        <slot name="group"></slot>
      </div>
      <ul v-if="$scopedSlots['group-list']" class="gl-mb-0 gl-ml-2 gl-pl-7 gl-text-subtle">
        <slot name="group-list"></slot>
      </ul>
    </section>

    <section>
      <gl-icon name="settings" /> <span>{{ s__('AdminUsers|Groups and project settings') }}</span>
      <div v-if="$scopedSlots.settings" class="gl-ml-5 gl-text-subtle">
        <slot name="settings"></slot>
      </div>
      <ul v-if="$scopedSlots['settings-list']" class="gl-mb-0 gl-ml-2 gl-pl-7 gl-text-subtle">
        <slot name="settings-list"></slot>
      </ul>
    </section>
  </div>
</template>
