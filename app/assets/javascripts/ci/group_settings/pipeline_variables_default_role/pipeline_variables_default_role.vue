<script>
import { GlFormGroup, GlFormRadio } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import getPipelineVariablesDefaultRoleSetting from './graphql/queries/get_pipeline_variables_default_role_group_setting.query.graphql';
import updatePipelineVariablesDefaultRoleSetting from './graphql/mutations/update_pipeline_variables_default_role_group_setting.mutation.graphql';

const DEFAULT_ROLE_DEVELOPER = 'DEVELOPER';
const DEFAULT_ROLE_MAINTAINER = 'MAINTAINER';
const DEFAULT_ROLE_NO_ONE = 'NO_ONE_ALLOWED';
const DEFAULT_ROLE_OWNER = 'OWNER';

export default {
  name: 'PipelineVariablesDefaultRole',
  errors: {
    updateError: __('There was a problem updating the pipeline variables minimum role setting.'),
  },
  ROLE_OPTIONS: [
    {
      text: __('No one allowed'),
      value: DEFAULT_ROLE_NO_ONE,
      help: __('Pipeline variables cannot be used.'),
    },
    {
      text: __('Owner'),
      value: DEFAULT_ROLE_OWNER,
    },
    {
      text: __('Maintainer'),
      value: DEFAULT_ROLE_MAINTAINER,
    },
    {
      text: __('Developer'),
      value: DEFAULT_ROLE_DEVELOPER,
    },
  ],
  components: { GlFormGroup, GlFormRadio },
  inject: ['fullPath'],
  data() {
    return {
      pipelineVariablesDefaultRole: null,
    };
  },
  apollo: {
    pipelineVariablesDefaultRole: {
      query: getPipelineVariablesDefaultRoleSetting,
      variables() {
        return {
          fullPath: this.fullPath,
        };
      },
      update({ group }) {
        return (
          group?.ciCdSettings?.pipelineVariablesDefaultRole?.toUpperCase() || DEFAULT_ROLE_NO_ONE
        );
      },
      error() {
        createAlert({
          message: __('There was a problem fetching the pipeline variables minimum role.'),
        });
      },
    },
  },
  methods: {
    async updateMinimumRole() {
      try {
        const {
          data: {
            namespaceSettingsUpdate: { errors },
          },
        } = await this.$apollo.mutate({
          mutation: updatePipelineVariablesDefaultRoleSetting,
          variables: {
            fullPath: this.fullPath,
            pipelineVariablesDefaultRole: this.pipelineVariablesDefaultRole,
          },
        });

        if (errors.length) {
          createAlert({ message: errors[0].message });
        }
      } catch {
        createAlert({ message: this.$options.errors.updateError });
      }
    },
  },
};
</script>

<template>
  <div class="gl-mb-5">
    <gl-form-group
      :label="__('Minimum role to use pipeline variables')"
      :label-description="
        __('Select the minimum role that is allowed to run a new pipeline with pipeline variables.')
      "
    >
      <gl-form-radio
        v-for="role in $options.ROLE_OPTIONS"
        :key="role.value"
        v-model="pipelineVariablesDefaultRole"
        :value="role.value"
        @change="updateMinimumRole"
      >
        {{ role.text }}
        <template v-if="role.help" #help>{{ role.help }}</template>
      </gl-form-radio>
    </gl-form-group>
  </div>
</template>
