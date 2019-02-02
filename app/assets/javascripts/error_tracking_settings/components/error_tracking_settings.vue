<script>
import { mapActions } from 'vuex';
import ProjectDropdown from './project_dropdown.vue';
import ErrorTrackingForm from './error_tracking_form.vue';

export default {
  name: 'ErrorTrackingSettings',
  components: { ProjectDropdown, ErrorTrackingForm },
  props: {
    listProjectsEndpoint: {
      type: String,
      required: true,
    },
    operationsSettingsEndpoint: {
      type: String,
      required: true,
    },
  },
  methods: {
    ...mapActions(['updateSettings']),
    handleSubmit() {
      this.updateSettings({
        operationsSettingsEndpoint: this.operationsSettingsEndpoint,
      });
    },
  },
};
</script>

<template>
  <div>
    <ErrorTrackingForm :list-projects-endpoint="listProjectsEndpoint" />
    <div class="form-group">
      <ProjectDropdown />
    </div>
    <button :disabled="$store.state.settingsLoading" class="btn btn-success" @click="handleSubmit">
      {{ __('Save changes') }}
    </button>
  </div>
</template>
