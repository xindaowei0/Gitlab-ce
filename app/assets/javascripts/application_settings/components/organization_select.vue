<script>
import { GlLoadingIcon } from '@gitlab/ui';
import { isUndefined, isBoolean } from 'lodash';
import OrganizationSelect from '~/vue_shared/components/entity_select/organization_select.vue';
import { getApplicationSettings } from '~/rest_api';

export default {
  components: { OrganizationSelect, GlLoadingIcon },
  props: {
    formId: {
      type: String,
      required: true,
    },
    organizationId: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      selectedOrganization: null,
      form: document.getElementById(this.formId),
      loading: false,
    };
  },
  computed: {
    inputs() {
      return this.form.querySelectorAll('input:not([type="hidden"])');
    },
    selects() {
      return this.form.querySelectorAll('select');
    },
  },
  watch: {
    selectedOrganization(newValue, oldValue) {
      if (oldValue === null) {
        return;
      }

      this.fetchApplicationSettings();
    },
  },
  methods: {
    onOrganizationSelectInput(selectedOrganization) {
      this.selectedOrganization = selectedOrganization;
    },
    async fetchApplicationSettings() {
      try {
        this.loading = true;
        this.form.classList.add('gl-hidden');
        const { data } = await getApplicationSettings();

        this.inputs.forEach((input) => {
          const inputName = input.name;
          const fieldName = inputName.replace('application_setting[', '').replace(']', '');
          const fieldValue = data[fieldName];

          if (input.type === 'checkbox' || input.type === 'radio') {
            if (isBoolean(fieldValue)) {
              if (fieldValue) {
                input.setAttribute('checked', 'checked');
                // eslint-disable-next-line no-param-reassign
                input.checked = true;
              } else {
                input.removeAttribute('checked');
                // eslint-disable-next-line no-param-reassign
                input.checked = false;
              }
            } else if (input.value?.toString() === fieldValue?.toString()) {
              input.setAttribute('checked', 'checked');
              // eslint-disable-next-line no-param-reassign
              input.checked = true;
            } else {
              input.removeAttribute('checked');
              // eslint-disable-next-line no-param-reassign
              input.checked = false;
            }
          }

          // eslint-disable-next-line no-param-reassign
          input.value = isUndefined(fieldValue) ? '' : fieldValue;
        });

        this.selects.forEach((select) => {
          const selectName = select.name;
          const fieldName = selectName.replace('application_setting[', '').replace(']', '');
          const fieldValue = data[fieldName];

          select.querySelectorAll('option').forEach((option) => {
            if (option.value?.toString() === fieldValue?.toString()) {
              option.setAttribute('selected', 'selected');
              // eslint-disable-next-line no-param-reassign
              option.selected = true;
            } else {
              option.removeAttribute('selected');
            }
          });

          const formAction = this.form.getAttribute('action');
          this.form.setAttribute(
            'action',
            formAction.replace(
              /(\/-\/organizations\/)([^/]+)(\/application_settings)/,
              `$1${this.selectedOrganization.path}$3`,
            ),
          );
        });
      } catch (error) {
        // handle error
        console.log(error);
      } finally {
        this.loading = false;
        this.form.classList.remove('gl-hidden');
      }
    },
  },
};
</script>

<template>
  <div>
    <organization-select
      label="Select organization"
      input-name=""
      input-id=""
      :initial-selection="organizationId"
      @input="onOrganizationSelectInput"
    />
    <gl-loading-icon v-if="loading" />
  </div>
</template>
