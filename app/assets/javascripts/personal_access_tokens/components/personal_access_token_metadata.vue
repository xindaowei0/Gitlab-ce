<script>
import { GlIcon } from '@gitlab/ui';
import { s__ } from '~/locale';
import { timeFormattedAsDateFull } from '../utils';

export default {
  name: 'PersonalAccessTokenMetadata',
  components: { GlIcon },
  props: {
    token: {
      type: Object,
      required: true,
    },
  },
  computed: {
    isTokenGranular() {
      return this.token.granular;
    },
    createdTimestamp() {
      return timeFormattedAsDateFull(this.token.createdAt);
    },
  },
  i18n: {
    type: s__('AccessTokens|Type'),
    legacyToken: s__('AccessTokens|Legacy token'),
    fineGrainedToken: s__('AccessTokens|Fine-grained token'),
    created: s__('AccessTokens|Created'),
  },
};
</script>

<template>
  <div>
    <div class="gl-font-bold">{{ $options.i18n.type }}</div>
    <div v-if="isTokenGranular" class="gl-mt-2">{{ $options.i18n.fineGrainedToken }}</div>
    <div v-else class="gl-mt-2">{{ $options.i18n.legacyToken }}</div>

    <div class="gl-mt-4 gl-font-bold">
      <gl-icon name="clock" class="gl-mr-2" />
      {{ $options.i18n.created }}
    </div>
    <div class="gl-mt-2">{{ createdTimestamp }}</div>
  </div>
</template>
