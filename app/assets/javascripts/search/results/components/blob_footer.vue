<script>
import { GlSprintf } from '@gitlab/ui';
import { s__ } from '~/locale';

export default {
  name: 'BlobFooter',
  components: {
    GlSprintf,
  },
  i18n: {
    showMore: s__('GlobalSearch|Show %{matches} more matches'),
    showLess: s__('GlobalSearch|Show less')
  },
  props: {
    matchCountTotal: {
      type: Number,
      required: false,
      default: 0,
    },
    matchCount: {
      type: Number,
      required: false,
      default: 0,
    },
  },
  data() {
    return {
      notShowingAll: true,
    };
  },
  computed: {
    howMuchMore() {
      return this.matchCountTotal - this.matchCount;
    }
  },
  methods: {
    handleShowMore() {
      this.notShowingAll = false;
      this.$emit('showMore');
    },
    handleShowLess() {
      this.notShowingAll = true;
      this.$emit('showLess');
    }
  }
};
</script>

<template>
  <div v-if="notShowingAll" class="showing-less">
    <a @click="handleShowMore">
      <gl-sprintf :message="$options.i18n.showMore">
        <template #matches>
          <span>{{ howMuchMore }}</span>
        </template>
      </gl-sprintf>
    </a>
  </div>
  <div v-else class="showing-more">
    <a @click="handleShowLess">
      {{ $options.i18n.showLess }}
    </a>
  </div>
</template>
