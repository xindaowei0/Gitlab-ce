<script>
import { GlFormRadioGroup, GlFormRadio, GlFormInput, GlButton } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { s__ } from '~/locale';
import SelectedNamespace from './selected_namespace.vue';

export default {
  name: 'BoundarySelector',
  components: {
    GlFormRadioGroup,
    GlFormRadio,
    GlFormInput,
    GlButton,
    SelectedNamespace,
    CrudComponent,
  },
  props: {
    boundary: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      namespaceInput: '',
      namespaceInputError: '',
      namespaces: [],
    };
  },
  computed: {
    isCustomSelected() {
      return this.boundary === 'SELECTED_MEMBERSHIPS';
    },
  },
  methods: {
    addNamespace() {
      if (!this.namespaceInput.length) {
        this.namespaceInputError = s__('AccessTokens|Path cannot be blank.');
      } else if (this.namespaces.includes(this.namespaceInput)) {
        this.namespaceInputError = s__('AccessTokens|Group or project already added.');
      } else {
        this.namespaces.push(this.namespaceInput);
        // Clear the input and any error messages after we add it.
        this.namespaceInput = '';
        this.namespaceInputError = '';
      }
    },
    removeNamespace(namespace) {
      this.namespaces = this.namespaces.filter((n) => n !== namespace);
    },
  },
  scopesHelpPagePath: helpPagePath('user/profile/personal_access_tokens', {
    anchor: 'personal-access-token-scopes',
  }),
};
</script>

<template>
  <div>
    <gl-form-radio-group :checked="boundary" @change="$emit('update:boundary', $event)">
      <gl-form-radio value="PERSONAL_PROJECTS">
        {{ s__('AccessTokens|Only personal projects') }}
      </gl-form-radio>
      <gl-form-radio value="ALL_MEMBERSHIPS">
        {{ s__("AccessTokens|All groups and projects that I'm a member of") }}
      </gl-form-radio>
      <gl-form-radio value="SELECTED_MEMBERSHIPS">
        {{ s__("AccessTokens|Only specific groups or projects that I'm a member of") }}
        <template #help>
          {{ s__('AccessTokens|Adding a group includes its subgroups and projects') }}
        </template>
      </gl-form-radio>
    </gl-form-radio-group>

    <crud-component
      v-if="isCustomSelected"
      class="gl-mt-2 gl-inline-block"
      body-class="gl-mr-3"
      title-class="gl-font-normal gl-flex-col gl-items-start"
      header-class="gl-items-start"
    >
      <template #title>
        <gl-form-input
          v-model="namespaceInput"
          :placeholder="s__('AccessTokens|gitlab-org/gitlab')"
          :state="!Boolean(namespaceInputError)"
          class="gl-w-48"
          @input="namespaceInputError = ''"
        />
        <div v-if="namespaceInputError" class="gl-self-start gl-text-red-500">
          {{ namespaceInputError }}
        </div>
      </template>
      <template #actions>
        <gl-button @click="addNamespace">
          {{ s__('AccessTokens|Add group or project') }}
        </gl-button>
      </template>
      <template v-if="!namespaces.length" #empty>
        <div class="gl-text-center">{{ s__('AccessTokens|No groups or projects added.') }}</div>
      </template>

      <ul class="gl-flex gl-list-none gl-flex-col gl-gap-3 gl-pl-2">
        <selected-namespace
          v-for="namespace in namespaces"
          :key="namespace"
          :path="namespace"
          @remove="removeNamespace(namespace)"
        />
      </ul>
    </crud-component>
  </div>
</template>
