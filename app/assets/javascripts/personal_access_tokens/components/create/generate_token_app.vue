<script>
import { GlForm, GlFormGroup, GlFormInput, GlFormTextarea, GlDatepicker } from '@gitlab/ui';
import PageHeading from '~/vue_shared/components/page_heading.vue';
import { getDateInFuture } from '~/lib/utils/datetime_utility';
import FineGrainedScope from './fine_grained_scope.vue';

const DEFAULT_TOKEN_LIFETIME = 30;

export default {
  name: 'GeneratePersonalAccessTokenApp',
  components: {
    PageHeading,
    GlForm,
    GlFormGroup,
    GlFormInput,
    GlFormTextarea,
    GlDatepicker,
    FineGrainedScope,
  },
  props: {
    maxTokenLifetime: {
      type: Number,
      required: false,
      default: null,
    },
  },
  data() {
    const daysFromNow = this.maxTokenLifetime
      ? Math.min(this.maxTokenLifetime, DEFAULT_TOKEN_LIFETIME)
      : DEFAULT_TOKEN_LIFETIME;

    return {
      name: '',
      description: '',
      expiration: getDateInFuture(new Date(), daysFromNow),
    };
  },
};
</script>

<template>
  <div>
    <page-heading :heading="s__('AccessTokens|Generate fine-grained token')">
      <template #description>
        {{
          s__(
            'AccessTokens|Fine-grained personal access tokens give you granular control over the specific resources and actions available to the token.',
          )
        }}
      </template>
    </page-heading>

    <gl-form>
      <section class="gl-w-[38em]">
        <gl-form-group
          :label="__('Name')"
          label-for="token-name"
          :invalid-feedback="s__('AccessTokens|Invalid field')"
        >
          <gl-form-input id="token-name" v-model="name" />
        </gl-form-group>

        <gl-form-group
          :label="__('Description')"
          label-for="token-description"
          :invalid-feedback="s__('AccessTokens|Invalid field')"
        >
          <gl-form-textarea id="token-description" v-model="description" />
        </gl-form-group>

        <gl-form-group
          :label="__('Expiration date')"
          label-for="token-expiration"
          :description="s__('AccessTokens|By default, tokens expire after 365 days.')"
          :invalid-feedback="s__('AccessTokens|Invalid field')"
        >
          <gl-datepicker v-model="expiration" show-clear-button />
        </gl-form-group>
      </section>

      <fine-grained-scope />
    </gl-form>
  </div>
</template>
