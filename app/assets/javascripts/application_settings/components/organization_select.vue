<script>
import OrganizationSelect from '~/vue_shared/components/entity_select/organization_select.vue';
import { getParameterByName, setUrlParams, visitUrl, getBaseURL } from '~/lib/utils/url_utility';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';

export default {
  components: { OrganizationSelect },
  props: {
    section: {
      type: Object,
      required: true,
    },
  },
  computed: {
    organizationId() {
      return getParameterByName(this.section.id) || '1';
    },
  },
  methods: {
    onOrganizationSelectInput(selectedOrganization) {
      visitUrl(
        setUrlParams(
          { [this.section.id]: getIdFromGraphQLId(selectedOrganization.id) },
          `${getBaseURL()}${window.location.pathname}#${this.section.jsId}`,
        ),
      );
    },
  },
};
</script>

<template>
  <organization-select
    label="Select organization"
    input-name=""
    input-id=""
    :initial-selection="organizationId"
    @input="onOrganizationSelectInput"
  />
</template>
