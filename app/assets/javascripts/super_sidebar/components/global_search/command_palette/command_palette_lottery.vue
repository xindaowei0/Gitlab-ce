<script>
import { GlSprintf } from '@gitlab/ui';
import { random } from 'lodash';
import { s__ } from '~/locale';

export default {
  name: 'CommandPaletteLottery',
  components: {
    GlSprintf,
  },
  i18n: [
    s__('GlobalSearch|Type %{linkStart}@%{linkEnd} to search for users'),
    s__('GlobalSearch|Type %{linkStart}\u003E%{linkEnd} to search for pages or actions'),
    s__('GlobalSearch|Type %{linkStart}:%{linkEnd} to search for projects'),
    s__('GlobalSearch|Type %{linkStart}~%{linkEnd} to search for files'),
  ],
  computed: {
    getTipNum() {
      const max = this.$options.i18n.length - 1;
      return random(0, max);
    },
  },
};
</script>

<template>
  <span>
    <gl-sprintf :message="$options.i18n[getTipNum]">
      <template #link="{ content }">
        <kbd class="gl-font-base gl-py-2 vertical-align-normalization">{{ content }}</kbd>
      </template>
    </gl-sprintf>
  </span>
</template>
