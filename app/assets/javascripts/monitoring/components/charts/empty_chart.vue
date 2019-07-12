<script>
import chartEmptyStateIllustration from '@gitlab/svgs/dist/illustrations/chart-empty-state.svg';
import { debounceByAnimationFrame } from '~/lib/utils/common_utils';
import { chartHeight } from '../../constants';

export default {
  props: {
    containerWidth: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      height: chartHeight,
      width: 0,
    };
  },
  computed: {
    svgStyle() {
      return {
        height: `${this.height}px`,
        width: `${this.width}px`,
        debouncedResizeCallback: {},
      };
    },
  },
  watch: {
    containerWidth: 'onResize',
  },
  beforeDestroy() {
    window.removeEventListener('resize', this.debouncedResizeCallback);
  },
  created() {
    this.chartEmptyStateIllustration = chartEmptyStateIllustration;
    this.debouncedResizeCallback = debounceByAnimationFrame(this.onResize);
    window.addEventListener('resize', this.debouncedResizeCallback);
  },
  methods: {
    onResize() {
      const { width } = this.$refs.emptyStateContainer.$el.getBoundingClientRect();
      this.width = width;
    },
  },
};
</script>
<template>
  <div class="prometheus-graph col-12 col-lg-6">
    <div ref="emptyStateContainer" :style="svgStyle" v-html="chartEmptyStateIllustration"></div>
  </div>
</template>
