<script>
import { humanTimeframe, newDate } from '~/lib/utils/datetime_utility';

export default {
  name: 'HumanTimeframe',
  props: {
    from: {
      type: String,
      required: true,
    },
    till: {
      type: String,
      required: true,
    },
  },
  computed: {
    timeframe() {
      return humanTimeframe(newDate(this.from), newDate(this.till));
    },
  },
};
</script>
<template>
  <span>{{ timeframe }}</span>
</template>
