<script>
import { GlFormGroup, GlFormInput } from '@gitlab/ui';
import { I18N } from '../constants';

export default {
  name: 'StatusCheckForm',
  components: {
    GlFormGroup,
    GlFormInput,
  },
  data() {
    return {
      serviceName: '',
      apiUrl: '',
    };
  },
  I18N,
  serviceNameInput: 'service-name-input',
  apiUrlInput: 'api-url-input',
};
</script>

<template>
  <form novalidate>
    <gl-form-group
      :label="$options.I18N.statusCheckForm.serviceNameLabel"
      :label-for="$options.serviceNameInput"
      :description="$options.I18N.statusCheckForm.serviceNameDescription"
      class="gl-border-none"
      data-testid="service-name-group"
    >
      <gl-form-input
        :id="$options.serviceNameInput"
        :value="serviceName"
        data-testid="service-name-input"
        autofocus
      />
    </gl-form-group>

    <gl-form-group
      :label="$options.I18N.statusCheckForm.apiLabel"
      :label-for="$options.apiUrlInput"
      :description="$options.I18N.statusCheckForm.apiDescription"
      class="gl-border-none"
      data-testid="api-url-group"
    >
      <!-- eslint-disable @gitlab/vue-require-i18n-attribute-strings -->
      <gl-form-input
        :id="$options.apiUrlInput"
        :value="apiUrl"
        data-testid="api-url-input"
        placeholder="https://api.gitlab.com"
      />
    </gl-form-group>
  </form>
</template>
