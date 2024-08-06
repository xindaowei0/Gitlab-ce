<script>
import { GlFormFields, GlForm, GlLoadingIcon, GlButton } from '@gitlab/ui';
import SettingsBlock from '~/vue_shared/components/settings/settings_block.vue';
import { getApplicationSettings } from '~/rest_api';
import OrganizationSelect from '~/vue_shared/components/entity_select/organization_select.vue';

export default {
  components: { SettingsBlock, OrganizationSelect, GlFormFields, GlForm, GlLoadingIcon, GlButton },
  props: {
    id: {
      type: String,
      required: true,
    },
    fields: {
      type: Object,
      required: true,
    },
    organizationId: {
      type: Number,
      required: true,
    },
    showOrganizationSelect: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      formValues: Object.keys(this.fields).reduce(
        (accumulator, field) => ({ ...accumulator, [field]: '' }),
        {},
      ),
      loading: true,
      selectedOrganization: null,
    };
  },
  computed: {
    formId() {
      // eslint-disable-next-line @gitlab/require-i18n-strings
      return `${this.id}-form`;
    },
  },
  watch: {
    selectedOrganization() {
      this.fetchApplicationSettings();
    },
  },
  created() {
    if (!this.showOrganizationSelect) {
      this.fetchApplicationSettings();
    }
  },
  methods: {
    onOrganizationSelectInput(selectedOrganization) {
      this.selectedOrganization = selectedOrganization;
    },
    async fetchApplicationSettings() {
      try {
        this.loading = true;
        const { data } = await getApplicationSettings();

        Object.keys(this.fields).forEach((field) => {
          this.formValues[field] = data[field] || this.fields[field].defaultValue;
        });
      } catch (error) {
        // handle error
      } finally {
        this.loading = false;
      }
    },
  },
};
</script>

<template>
  <settings-block :id="id">
    <template #title><slot name="title"></slot></template>
    <template #description><slot name="description"></slot></template>
    <organization-select
      v-if="showOrganizationSelect"
      label="Select organization"
      input-name="null"
      input-id="null"
      :initial-selection="organizationId"
      @input="onOrganizationSelectInput"
    />
    <gl-loading-icon v-if="loading" />
    <div v-else>
      <gl-form :id="formId">
        <gl-form-fields v-model="formValues" :form-id="formId" :fields="fields">
          <template v-for="slot in Object.keys($scopedSlots)" #[slot]="props">
            <slot :name="slot" v-bind="props"></slot>
          </template>
        </gl-form-fields>
        <div>
          <gl-button type="submit" variant="confirm" class="js-no-auto-disable"
            >Save changes</gl-button
          >
          <p v-if="selectedOrganization" class="gl-text-secondary gl-mt-3">
            Changes apply to {{ selectedOrganization.name }} organization
          </p>
        </div>
      </gl-form>
    </div>
  </settings-block>
</template>
