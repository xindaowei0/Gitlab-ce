<script>
import { GlIcon, GlCard, GlSprintf } from '@gitlab/ui';

export default {
  name: 'RepositoryHealthPerformanceOptimizations',
  components: {
    GlIcon,
    GlCard,
    GlSprintf,
  },
  props: {
    healthDetails: {
      type: Object,
      required: true,
    },
  },
  computed: {
    commitGraph() {
      return this.healthDetails?.commitGraph || {};
    },
    multiPackIndex() {
      return this.healthDetails?.multiPackIndex || {};
    },
    multiPackIndexBitmap() {
      return this.healthDetails?.multiPackIndexBitmap || {};
    },
  },
  methods: {
    featureStatusIcon(status) {
      return status ? 'check-circle' : 'canceled-circle';
    },
    featureStatusColor(status) {
      return status ? 'gl-text-green-600' : '';
    },
  },
};
</script>

<template>
  <div class="gl-my-6">
    <h6 class="gl-mb-5">
      <gl-icon name="dashboard" class="gl-mr-3" />{{ s__('UsageQuota|Performance optimizations') }}
    </h6>
    <div class="gl-grid gl-gap-4 md:gl-grid-cols-2">
      <gl-card class="gl-bg-white">
        <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Commit graph') }}</p>
        <p>
          <gl-icon
            :name="featureStatusIcon(commitGraph.hasBloomFilters)"
            :class="featureStatusColor(commitGraph.hasBloomFilters)"
            class="gl-mr-3"
          />{{ s__('UsageQuota|Bloom filters') }}
        </p>
        <div>
          <p v-if="!commitGraph.hasGenerationDataOverflow">
            <gl-icon
              :name="featureStatusIcon(commitGraph.hasGenerationData)"
              :class="featureStatusColor(commitGraph.hasGenerationData)"
              class="gl-mr-3"
            />{{ s__('UsageQuota|Generation data filters') }}
          </p>
          <p v-if="commitGraph.hasGenerationDataOverflow">
            <gl-icon name="warning" class="gl-mr-3 gl-text-orange-600" />{{
              s__('UsageQuota|Generation data overflow')
            }}
          </p>
        </div>
        <p class="gl-mb-0 gl-text-sm gl-font-300">
          <gl-sprintf :message="s__('UsageQuota|Chain length: %{value}')">
            <template #value>
              {{ commitGraph.commitGraphChainLength }}
            </template>
          </gl-sprintf>
        </p>
      </gl-card>
      <gl-card class="gl-bg-white">
        <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Reachability bitmap') }}</p>
        <p v-if="healthDetails.bitmap">
          <gl-icon name="check-circle" class="gl-mr-3 gl-text-green-600" />{{
            s__('UsageQuota|Bitmap')
          }}
        </p>
        <p v-if="!healthDetails.bitmap" class="gl-text-orange-600">
          {{
            s__('UsageQuota|No bitmap found. Large repos benefit from bitmaps for faster clones.')
          }}
        </p>
      </gl-card>
      <gl-card class="gl-bg-white">
        <p class="gl-text-sm gl-font-300">{{ s__('UsageQuota|Multi-pack index bitmap') }}</p>
        <p>
          <gl-icon
            :name="featureStatusIcon(multiPackIndexBitmap.hasHashCache)"
            :class="featureStatusColor(multiPackIndexBitmap.hasHashCache)"
            class="gl-mr-3"
          />{{ s__('UsageQuota|Hash cache') }}
        </p>
        <p>
          <gl-icon
            :name="featureStatusIcon(multiPackIndexBitmap.hasLookupTable)"
            :class="featureStatusColor(multiPackIndexBitmap.hasLookupTable)"
            class="gl-mr-3"
          />{{ s__('UsageQuota|Lookup table') }}
        </p>
        <p class="gl-mb-0 gl-text-sm gl-font-300">
          <gl-sprintf :message="s__('UsageQuota|Packfile count: %{value}')">
            <template #value>
              {{ multiPackIndex.packfileCount }}
            </template>
          </gl-sprintf>
        </p>
      </gl-card>
    </div>
  </div>
</template>
