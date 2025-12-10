<script>
import { GlForm, GlFormGroup, GlFormInput, GlFormTextarea, GlButton } from '@gitlab/ui';
import PageHeading from '~/vue_shared/components/page_heading.vue';
import { s__ } from '~/locale';
import { ACCESS_SELECTED_MEMBERSHIPS_ENUM } from '../../constants';
import PersonalAccessTokenExpirationDate from './personal_access_token_expiration_date.vue';
import PersonalAccessTokenScopeSelector from './personal_access_token_scope_selector.vue';
import PersonalAccessTokenNamespaceSelector from './personal_access_token_namespace_selector.vue';
import PersonalAccessTokenPermissionsSelector from './personal_access_token_permissions_selector.vue';

export default {
  name: 'CreateGranularPersonalAccessTokenForm',
  components: {
    PageHeading,
    GlForm,
    GlFormGroup,
    GlFormInput,
    GlFormTextarea,
    PersonalAccessTokenExpirationDate,
    PersonalAccessTokenScopeSelector,
    PersonalAccessTokenNamespaceSelector,
    PersonalAccessTokenPermissionsSelector,
    GlButton,
  },
  props: {},
  data() {
    return {
      form: {
        name: '',
        desciption: '',
        expirationDate: null,
        access: null,
        resourceIds: [],
        permissions: [],
      },
      errors: {
        name: '',
        desciption: '',
        expirationDate: '',
        access: '',
        resourceIds: '',
        permissions: ''
      },
      isSubmitting: false,
    };
  },
  computed: {
    isFormValid() {
      return true;
    },
    renderNamespaceSelector() {
      return this.form.access === ACCESS_SELECTED_MEMBERSHIPS_ENUM;
    },
  },
  methods: {
    createGranularToken() {
      // TODO: validation
    },
  },
  i18n: {
    heading: s__('AccessTokens|Generate fine-grained token'),
    description: s__(
      'AccessTokens|Fine-grained personal access tokens give you granular control over the specific resources and actions available to the token.',
    ),
    nameLabel: s__('AccessTokens|Name'),
    descriptionLabel: s__('AccessTokens|Description'),
    cancelButton: s__('AccessTokens|Cancel'),
    createButton: s__('AccessTokens|Create token'),
  },
};
</script>

<template>
  <div>
    <page-heading :heading="$options.i18n.heading">
      <template #description>
        {{ $options.i18n.desciption }}
      </template>
    </page-heading>

    <gl-form class="js-quick-submit">
      <section class="gl-w-1/2">
        <gl-form-group
          :label="$options.i18n.nameLabel"
          label-for="token-name"
          :invalid-feedback="errors.name"
          :state="!errors.name"
        >
          <gl-form-input id="token-name" v-model="form.name" :state="!errors.name" />
        </gl-form-group>

        <gl-form-group
          :label="$options.i18n.descriptionLabel"
          label-for="token-description"
          :invalid-feedback="errors.description"
          :state="!errors.description"
        >
          <gl-form-textarea
            id="token-description"
            v-model="form.description"
            :state="!errors.description"
          />
        </gl-form-group>

        <personal-access-token-expiration-date
          v-model="form.expirationDate"
          :error="errors.expirationDate"
        />

        <personal-access-token-scope-selector v-model="form.access" :error="errors.access" />

        <personal-access-token-namespace-selector
          v-if="renderNamespaceSelector"
          v-model="form.resourceIds"
          :error="errors.resourceIds"
        />
      </section>

      <section class="gl-my-4"> <!-- todo: what are "user" permissions? -->
        <personal-access-token-permissions-selector
          v-if="renderNamespaceSelector"
          v-model="form.permissions"
          :error="errors.permissions"
        />
      </section>


      <section class="gl-mt-4">
        <gl-button>
          {{ $options.i18n.cancelButton }}
        </gl-button>

        <gl-button
          variant="confirm"
          :disabled="!isFormValid"
          :loading="isSubmitting"
          @click="createGranularToken"
        >
          {{ $options.i18n.createButton }}
        </gl-button>
      </section>
    </gl-form>
  </div>
</template>
