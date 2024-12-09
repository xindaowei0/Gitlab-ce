<script>
import { isEmpty } from 'lodash';
import * as translations from '~/ml/experiment_tracking/routes/experiments/show/translations';

export default {
  name: 'ExperimentMetadata',
  components: {},
  props: {
    experiment: {
      type: Object,
      required: true,
    },
  },
  computed: {
    hasMetadata() {
      return !isEmpty(this.experiment.metadata);
    },
  },
  i18n: translations,
};
</script>

<template>
  <section>
    <div class="experiment-metadata">
      <h3 :class="$options.HEADER_CLASSES">{{ $options.i18n.METADATA_LABEL }}</h3>

      <table v-if="hasMetadata">
        <tbody>
          <tr v-for="item in experiment.metadata" :key="item.name">
            <td class="gl-font-bold">{{ item.name }}</td>
            <td>{{ item.value }}</td>
          </tr>
        </tbody>
      </table>

      <div v-else class="gl-text-subtle">{{ $options.i18n.NO_METADATA_MESSAGE }}</div>
    </div>
  </section>
</template>
