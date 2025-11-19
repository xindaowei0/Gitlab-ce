<script>
import AccessTokens from '~/vue_shared/access_tokens/components/access_tokens.vue';
import AccessTokenTable from '~/vue_shared/access_tokens/components/access_token_table.vue';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import TokensCrud from './tokens_crud.vue';

// This component is a thin wrapper around <access-tokens> and uses the new <tokens-crud> table if
// the fineGrainedPersonalAccessTokens feature flag is on, and the old <access-token-table> if the
// feature flag is off.
export default {
  name: 'PersonalAccessTokensApp',
  components: { AccessTokens, TokensCrud, AccessTokenTable },
  mixins: [glFeatureFlagsMixin()],
  props: AccessTokens.props,
};
</script>

<template>
  <access-tokens v-bind="$props">
    <template #table="{ tokens, busy }">
      <tokens-crud
        v-if="glFeatures.fineGrainedPersonalAccessTokens"
        class="gl-mb-5"
        :tokens="tokens"
        :loading="busy"
      />
      <access-token-table v-else :tokens="tokens" :busy="busy" />
    </template>
  </access-tokens>
</template>
