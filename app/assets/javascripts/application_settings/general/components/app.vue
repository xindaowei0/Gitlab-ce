<script>
import ApplicationSettingsVisibilityAndAccess from './applications_settings_visibility_and_access.vue';

export default {
  components: { ApplicationSettingsVisibilityAndAccess },
  props: {
    organizationId: {
      type: Number,
      required: true,
    },
    showOrganizationSelect: {
      type: Boolean,
      required: true,
    },
  },
};
</script>

<template>
  <application-settings-visibility-and-access
    :organization-id="organizationId"
    :show-organization-select="showOrganizationSelect"
  />
</template>
