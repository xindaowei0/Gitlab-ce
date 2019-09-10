<script>
import { mapActions, mapState } from 'vuex';

import RegionDropdown from './region_dropdown.vue';
import RoleNameDropdown from './role_name_dropdown.vue';
import SecurityGroupDropdown from './security_group_dropdown.vue';
import SubnetDropdown from './subnet_dropdown.vue';
import VPCDropdown from './vpc_dropdown.vue';

export default {
  components: {
    RegionDropdown,
    RoleNameDropdown,
    SecurityGroupDropdown,
    SubnetDropdown,
    VPCDropdown,
  },
  mounted() {
    this.fetchRegions();
  },
  computed: {
    ...mapState(['isLoadingRegions', 'loadingRegionsError', 'regions']),
  },
  methods: {
    ...mapActions(['fetchRegions']),
  },
};
</script>
<template>
  <form name="eks-cluster-configuration-form">
    <div class="form-group">
      <label class="label-bold" name="role" for="eks-role">
        {{ s__('ClusterIntegration|Role name') }}
      </label>
      <region-dropdown
        :regions="regions"
        :error="loadingRegionsError"
        :loading="isLoadingRegions"
      />
    </div>
    <div class="form-group">
      <label class="label-bold" name="role" for="eks-role">
        {{ s__('ClusterIntegration|Role name') }}
      </label>
      <role-name-dropdown />
    </div>
  </form>
</template>
