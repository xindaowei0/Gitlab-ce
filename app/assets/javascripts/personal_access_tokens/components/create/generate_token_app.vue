<script>
import {
  GlForm,
  GlFormGroup,
  GlFormInput,
  GlFormTextarea,
  GlDatepicker,
  GlSprintf,
  GlLink,
  GlButton,
} from '@gitlab/ui';
import PageHeading from '~/vue_shared/components/page_heading.vue';
import { getDateInFuture } from '~/lib/utils/datetime_utility';
import { helpPagePath } from '~/helpers/help_page_helper';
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
    GlSprintf,
    GlLink,
    GlButton,
    FineGrainedScope,
  },
  props: {
    maxTokenLifetime: {
      type: Number,
      required: false,
      default: null,
    },
    isTokenExpirationRequired: {
      type: Boolean,
      required: true,
    },
    personalAccessTokensPath: {
      type: String,
      required: true,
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
      permissions: [],
    };
  },
  computed: {
    minExpirationDate() {
      return getDateInFuture(new Date(), 1);
    },
    maxExpirationDate() {
      return this.maxTokenLifetime ? getDateInFuture(new Date(), this.maxTokenLifetime) : null;
    },
  },
  methods: {
    createToken() {
      let expirationDateString;

      if (this.expiration) {
        const now = new Date();
        // When picking a date from the datepicker, the time will be 00:00:00. We need to change the
        // time to the current time so that the date is exactly n number of days ahead, down to the
        // millisecond.
        this.expiration.setHours(
          now.getHours(),
          now.getMinutes(),
          now.getSeconds(),
          now.getMilliseconds(),
        );
        // Convert the date to a ISO string (which is always in UTC), then get only the date from
        // it.
        expirationDateString = this.expiration.toISOString().slice(0, 10);
      }

      // TODO: Add actual API call.
      console.log('form data', {
        name: this.name,
        description: this.description,
        expiration: expirationDateString,
        permissions: this.permissions,
      });
    },
  },
  tokenLifetimeHelpPage: helpPagePath('administration/settings/account_and_limit_settings', {
    anchor: 'limit-the-lifetime-of-access-tokens',
  }),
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
          :invalid-feedback="s__('AccessTokens|Invalid field')"
        >
          <template v-if="maxTokenLifetime" #description>
            <gl-sprintf
              :message="
                s__(
                  'AccessTokens|An administrator has set the maximum token lifetime to %{days} days. %{linkStart}Learn more%{linkEnd}.',
                )
              "
            >
              <template #days>{{ maxTokenLifetime }}</template>
              <template #link="{ content }">
                <gl-link :href="$options.tokenLifetimeHelpPage">{{ content }}</gl-link>
              </template>
            </gl-sprintf>
          </template>
          <gl-datepicker
            v-model="expiration"
            :show-clear-button="!isTokenExpirationRequired"
            :min-date="minExpirationDate"
            :max-date="maxExpirationDate"
          />
        </gl-form-group>
      </section>

      <fine-grained-scope v-model="permissions" class="gl-mb-6" />

      <gl-button :href="personalAccessTokensPath">
        {{ __('Cancel') }}
      </gl-button>
      <gl-button variant="confirm" class="gl-ml-2" @click="createToken">
        {{ s__('AccessTokens|Generate token') }}
      </gl-button>
    </gl-form>
  </div>
</template>
