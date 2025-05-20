<script>
import { GlSprintf, GlLink } from '@gitlab/ui';

export default {
  name: 'GroupRunnersEmptyState',
  components: {
    GlSprintf,
    GlLink,
  },
  inject: {
    canCreateRunnerForGroup: {
      default: false,
    },
    groupRunnersPath: {
      default: null,
    },
  },
  props: {
    groupRunnersEnabled: {
      type: Boolean,
      default: false,
      required: false,
    },
  },
};
</script>
<template>
  <div v-if="groupRunnersEnabled">
    {{ __('This group does not have any group runners yet.') }}
    <template v-if="canCreateRunnerForGroup">
      <gl-sprintf
        :message="
          s__('Runners|To register them, go to the %{linkStart}group\'s Runners page%{linkEnd}.')
        "
      >
        <template #link="{ content }">
          <gl-link v-if="groupRunnersPath" :href="groupRunnersPath">{{ content }}</gl-link>
          <span v-else>{{ content }}</span>
        </template>
      </gl-sprintf>
    </template>
    <template v-else>
      {{ __('Ask your group owner to set up a group runner.') }}
    </template>
  </div>
  <div v-else>
    {{
      s__('Runners|Group runners are not enabled for this project. Enable them first to use them.')
    }}
  </div>
</template>
