<script>
import { GlButton, GlFormGroup, GlFormInput, GlLink } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';

export default {
  components: {
    GlButton,
    GlFormGroup,
    GlFormInput,
    GlLink,
  },
  props: {
    operationsSettingsEndpoint: {
      type: String,
      required: true,
    },
    externalDashboardPath: {
      type: String,
      required: false,
      default: '',
    },
    externalDashboardHelpPagePath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      userDashboardPath: '',
    };
  },
  computed: {
    submitMethod() {
      return this.externalDashboardPath.length ? 'patch' : 'put';
    },
  },
  methods: {
    submitForm() {
      axios
        .put(this.operationsSettingsEndpoint, {
          project: {
            metrics_setting_attributes: {
              external_dashboard_url: encodeURIComponent(this.userDashboardPath),
            },
          },
        })
        .then(data => {
          // TODO: handle success
        })
        .catch(error => {
          // TODO: handle error
        });
    },
  },
};
</script>

<template>
  <section class="settings expanded">
    <div class="settings-header">
      <h4 class="js-section-header">
        {{ s__('ExternalMetrics|External Dashboard') }}
      </h4>
      <p class="js-section-sub-header">
        {{
          s__(
            'ExternalMetrics|Add a button to the metrics dashboard linking directly to your existing external dashboards.',
          )
        }}
        <gl-link :href="externalDashboardHelpPagePath">{{ __('Learn more') }}</gl-link>
      </p>
    </div>
    <div class="settings-content">
      <form>
        <gl-form-group
          :label="s__('ExternalMetrics|Full dashboard URL')"
          :description="s__('ExternalMetrics|Enter the URL of the dashboard you want to link to')"
        >
          <gl-form-input
            v-model="userDashboardPath"
            :value="externalDashboardPath"
            placeholder="https://my-org.gitlab.io/my-dashboards"
          />
        </gl-form-group>
        <gl-button variant="success" @click="submitForm">
          {{ __('Save Changes') }}
        </gl-button>
      </form>
    </div>
  </section>
</template>
