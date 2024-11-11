<script>
import { GlTableLite, GlCollapsibleListbox, GlFormRadioGroup, GlFormRadio } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import jobTokenPoliciesQuery from '../graphql/queries/job_token_policies.query.graphql';

const tableFields = [
  {
    key: 'text',
    label: s__('JobToken|Resource'),
    class: '!gl-border-none !gl-py-3 !gl-align-middle gl-w-8 gl-whitespace-nowrap',
  },
  { key: 'policies', label: __('Permissions'), class: '!gl-border-none !gl-py-3 gl-w-2' },
];

export default {
  components: { GlTableLite, GlCollapsibleListbox, GlFormRadioGroup, GlFormRadio },
  data() {
    return {
      jobTokenPolicies: [],
      currentPolicies: ['READ_CONTAINERS', 'ADMIN_PACKAGES'],
      selectedPolicies: {},
    };
  },
  apollo: {
    jobTokenPolicies: {
      query: jobTokenPoliciesQuery,
      result() {
        // Initialize the selected policies using the category values.
        this.selectedPolicies = this.jobTokenPolicies.reduce((acc, category) => {
          acc[category.value] = '';
          return acc;
        }, {});

        // Set the selected policies.
        this.currentPolicies.forEach((policyValue) => {
          const category = this.policyCategoryLookup[policyValue];
          this.selectedPolicies[category] = policyValue;
        });
      },
    },
  },
  computed: {
    policyCategoryLookup() {
      return this.jobTokenPolicies.reduce((acc, category) => {
        category.policies.forEach((policy) => {
          acc[policy.value] = category.value;
        });
        return acc;
      }, {});
    },
  },
  watch: {
    selectedPolicies() {
      this.$emit('update', Object.values(this.selectedPolicies).filter(Boolean));
    },
  },
  methods: {
    getDropdownItems(items) {
      return [{ text: __('None'), value: '' }, ...items];
    },
    selectPolicy(policyValue, category) {
      this.selectedPolicies = { ...this.selectedPolicies, [category.value]: policyValue };
    },
  },
  i18n: {
    defaultPermissions: __('Use the standard permissions model based on user membership and roles'),
    fineGrainedPermissions: __('Apply permissions that grant access to individual resources'),
  },
  tableFields,
};
</script>

<template>
  <div>
    <label>{{ __('Permissions') }}</label>
    <gl-form-radio-group id="permissions-radio-group">
      <gl-form-radio value="off">
        {{ __('Default permissions') }}
        <template #help>{{ $options.i18n.defaultPermissions }}</template>
      </gl-form-radio>
      <gl-form-radio value="on">
        {{ __('Fine-grained permissions') }}
        <template #help>{{ $options.i18n.fineGrainedPermissions }}</template>
      </gl-form-radio>
    </gl-form-radio-group>

    <div class="gl-grid gl-grid-cols-2 gl-items-center gl-gap-3">
      <div class="gl-contents">
        <label>{{ s__('JobToken|Resource') }}</label>
        <label>{{ __('Permissions') }}</label>
      </div>
      <div v-for="category in jobTokenPolicies" :key="category.value" class="gl-contents">
        <span>{{ category.text }}</span>
        <gl-collapsible-listbox
          :items="getDropdownItems(category.policies)"
          :selected="selectedPolicies[category.value]"
          block
          @select="selectPolicy($event, category)"
        />
      </div>
    </div>

    <gl-table-lite v-if="jobTokenPolicies" :fields="$options.tableFields" :items="jobTokenPolicies">
      <template #cell(policies)="{ value, item }">
        <gl-collapsible-listbox
          :items="getDropdownItems(value)"
          :selected="selectedPolicies[item.value]"
          block
          @select="selectPolicy($event, item)"
        />
      </template>
    </gl-table-lite>
  </div>
</template>
