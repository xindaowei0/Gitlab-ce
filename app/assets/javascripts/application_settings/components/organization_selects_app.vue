<script>
import { MountingPortal } from 'portal-vue';
import OrganizationSelect from './organization_select.vue';

export default {
  components: { MountingPortal, OrganizationSelect },
  props: {
    sections: {
      type: Array,
      required: true,
    },
  },
  methods: {
    mountTo(selector) {
      return `.${selector}`;
    },
  },
};
</script>

<template>
  <div>
    <mounting-portal
      v-for="section in sections"
      :key="section.id"
      :mount-to="mountTo(section.organizationSelectSelector)"
    >
      <organization-select :section="section" />
    </mounting-portal>
  </div>
</template>
