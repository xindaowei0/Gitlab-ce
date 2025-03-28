<script>
import { GlButton, GlTabs } from '@gitlab/ui';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import RegistrationDropdown from '~/ci/runner/components/registration/registration_dropdown.vue';
import RunnersTab from '~/ci/runner/project_runners_settings/components/runners_tab.vue';

export default {
  name: 'ProjectRunnersSettingsApp',
  components: {
    GlButton,
    GlTabs,
    CrudComponent,
    RegistrationDropdown,
    RunnersTab,
  },
  inject: [
    'canCreateRunner',
    'canCreateRunnerGroup',
    'canRegisterRunnerGroup',
    'allowRegistrationToken',
    'registrationToken',
    'newProjectRunnerPath',
    'projectRunnersActions',
    // Group runners toggle
    'projectGroup',
    'groupRunnersEnabled',
    'groupRunnersPath',
    'toggleGroupRunnersProjectRunnersPath',
    // Shared runners toggle
    'isDisabledAndUnoverridable',
    'isEnabled',
    'updatePath',
    'groupName',
    'groupSettingsPath',
  ],
};
</script>
<template>
  <crud-component :title="s__('Runners|Runners')" body-class="!gl-m-0">
    <template #actions>
      <gl-button v-if="canCreateRunner" size="small" :href="newProjectRunnerPath">{{
        s__('Runners|New project runner')
      }}</gl-button>
      <registration-dropdown
        size="small"
        type="PROJECT_TYPE"
        :allow-registration-token="allowRegistrationToken"
        :registration-token="registrationToken"
      />
    </template>

    <gl-tabs>
      <runners-tab />
      <runners-tab :title="__('Group')" type="group" />
      <runners-tab :title="__('Instance')" type="instance" />
    </gl-tabs>
  </crud-component>
</template>
