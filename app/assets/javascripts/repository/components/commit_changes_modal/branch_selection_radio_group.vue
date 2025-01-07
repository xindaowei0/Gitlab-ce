<script>
import { GlFormRadio, GlFormRadioGroup, GlSprintf } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'BranchSelectionRadioGroup',
  components: {
    GlFormRadioGroup,
    GlFormRadio,
    GlSprintf,
  },
  i18n: {
    BRANCH: __('Branch'),
    CURRENT_BRANCH_LABEL: __('Commit to the current %{branchName} branch'),
    NEW_BRANCH_LABEl: __('Commit to a new branch'),
  },
  props: {
    value: {
      type: Boolean,
      required: true,
    },
    loading: {
      type: Boolean,
      required: true,
    },
    originalBranch: {
      type: String,
      required: true,
    },
  },
  methods: {
    updateValue(val) {
      this.$emit('input', val);
    },
  },
};
</script>

<template>
  <gl-form-radio-group
    :value="value"
    name="branch_selection"
    :label="$options.i18n.BRANCH"
    @input="updateValue"
  >
    <gl-form-radio :value="false" :disabled="loading">
      <gl-sprintf :message="$options.i18n.CURRENT_BRANCH_LABEL">
        <template #branchName
          ><code>{{ originalBranch }}</code></template
        >
      </gl-sprintf>
    </gl-form-radio>
    <gl-form-radio :value="true" :disabled="loading">
      {{ $options.i18n.NEW_BRANCH_LABEl }}
    </gl-form-radio>
  </gl-form-radio-group>
</template>
