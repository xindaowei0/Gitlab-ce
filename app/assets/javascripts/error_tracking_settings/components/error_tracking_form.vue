<script>
import { mapActions } from 'vuex';
import Icon from '~/vue_shared/components/icon.vue';

export default {
  name: 'ErrorTrackingForm',
  components: { Icon },
  props: {
    listProjectsEndpoint: {
      type: String,
      required: true,
    },
  },
  computed: {
    hasConnectError() {
      return this.$store.state.connectError;
    },
    showCheck() {
      return this.$store.state.connectSuccessful;
    },
    // Two-way computed property pattern: https://vuex.vuejs.org/guide/forms.html#two-way-computed-property
    apiHost: {
      get() {
        return this.$store.state.apiHost;
      },
      set(apiHost) {
        this.updateApiHost(apiHost);
      },
    },
    enabled: {
      get() {
        return this.$store.state.enabled;
      },
      set(enabled) {
        this.updateEnabled(enabled);
      },
    },
    token: {
      get() {
        return this.$store.state.token;
      },
      set(token) {
        this.updateToken(token);
      },
    },
  },
  methods: {
    ...mapActions(['fetchProjects', 'updateApiHost', 'updateToken', 'updateEnabled']),
    handleConnectClick() {
      this.fetchProjects({
        listProjectsEndpoint: this.listProjectsEndpoint,
        apiHost: this.apiHost,
        token: this.token,
      });
    },
    mounted() {
      const inputElement = this.$refs.input.$el;
      inputElement.value = 'some value';
      inputElement.dispatchEvent(new Event('input'));
    },
  },
};
</script>

<template>
  <div>
    <div class="form-check form-group">
      <input
        id="project_error_tracking_setting_attributes_enabled"
        v-model="enabled"
        class="form-check-input"
        type="checkbox"
      />
      <label class="form-check-label" for="project_error_tracking_setting_attributes_enabled">{{
        s__('Error Tracking|Active')
      }}</label>
    </div>
    <div class="form-group">
      <label class="label-bold" for="project_error_tracking_setting_attributes_api_host">{{
        s__('Error Tracking|Sentry API URL')
      }}</label>
      <div class="row">
        <div class="col-8 col-md-9 gl-pr-0">
          <input
            id="project_error_tracking_setting_attributes_api_host"
            v-model="apiHost"
            class="form-control"
            :placeholder="__('https://mysentryserver.com')"
          />
        </div>
      </div>
      <p class="form-text text-muted">
        {{ __('Find your hostname in your Sentry account settings page') }}
      </p>
    </div>
    <div class="form-group">
      <div :class="hasConnectError ? 'gl-show-field-errors' : ''">
        <label class="label-bold" for="project_error_tracking_setting_attributes_token">{{
          s__('Error Tracking|Auth Token')
        }}</label>
        <div class="row">
          <div class="col-8 col-md-9 gl-pr-0">
            <input
              id="project_error_tracking_setting_attributes_token"
              v-model="token"
              class="form-control form-control-inline gl-field-error-outline"
            />
          </div>
          <div class="col-4 col-md-3 gl-pl-0">
            <button class="btn btn-success prepend-left-5" @click="handleConnectClick">
              {{ s__('Error Tracking|Connect') }}
            </button>
            <icon
              v-show="showCheck"
              class="prepend-left-5 text-success align-middle"
              :aria-label="__('Projects Successfully Retrieved')"
              name="check-circle"
            />
          </div>
        </div>
        <p v-if="hasConnectError" class="gl-field-error">
          {{ __('Connection has failed. Re-check Auth Token and try again.') }}
        </p>
        <p v-else class="form-text text-muted">
          {{ __("After adding your Auth Token, use the 'Connect' button to load projects") }}
        </p>
      </div>
    </div>
  </div>
</template>
