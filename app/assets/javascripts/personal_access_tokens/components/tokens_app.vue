<script>
import AccessTokens from '~/vue_shared/access_tokens/components/access_tokens.vue';
import AccessTokenTable from '~/vue_shared/access_tokens/components/access_token_table.vue';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import TokensCrud from './tokens_crud.vue';

export default {
  name: 'PersonalAccessTokensApp',
  components: { AccessTokens, TokensCrud, AccessTokenTable },
  mixins: [glFeatureFlagsMixin()],
  props: {
    id: {
      type: Number,
      required: true,
    },
    tokenName: {
      type: String,
      required: false,
      default: '',
    },
    tokenDescription: {
      type: String,
      required: false,
      default: '',
    },
    tokenScopes: {
      type: Array,
      required: false,
      default: () => [],
    },
  },
};
</script>

<template>
  <access-tokens
    :id="id"
    :token-name="tokenName"
    :token-description="tokenDescription"
    :token-scopes="tokenScopes"
  >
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
