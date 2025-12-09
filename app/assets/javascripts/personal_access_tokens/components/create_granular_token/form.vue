<script>
import {
  GlForm,
  GlFormGroup,
  GlFormInput,
  GlFormTextarea,
  GlButton
} from '@gitlab/ui';
import PageHeading from '~/vue_shared/components/page_heading.vue';
import ExpirationDate from './expiration_date.vue';
import AccessRadioGroup from './access_radio_group.vue';
import GroupAndProjectSelector from './group_and_project_selector.vue';

import { s__, __ } from '~/locale';

export default {
  name: 'CreateGranularTokenForm',
  components: {
    PageHeading,
    GlForm,
    GlFormGroup,
    GlFormInput,
    GlFormTextarea,
    ExpirationDate,
    AccessRadioGroup,
    GroupAndProjectSelector,
    GlButton
  },
  props: {},
  data() {
    return {
      form: {
        name: '',
        desciption: '',
        expirationDate: null,
        access: null,
        resource_ids: [],
        permissions: []
      },
      errors: {
        name: '',
        desciption: ''
      },
      isSubmitting: false
    }
  },
  computed: {
    isFormValid() {
      return true;
    }
  },
  methods: {
    createGranularToken() {
      
    }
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
          <gl-form-input 
            id="token-name" 
            v-model="form.name" 
            :state="!errors.name"
          />
        </gl-form-group>

        <gl-form-group
          :label="$options.i18n.descriptionLabel"
          label-for="token-description"
          :invalid-feedback="errors.desciption"
          :state="!errors.desciption"
        >
          <gl-form-textarea id="token-description" v-model="form.description" />
        </gl-form-group>

        <expiration-date v-model="form.expirationDate" />

      
        <access-radio-group v-model="form.access" />
        <group-and-project-selector v-model="form.resource_ids" /> <!-- TODO if groupaccess -->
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
