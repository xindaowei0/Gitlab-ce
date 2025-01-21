<script>
import { GlDropdown, GlDropdownItem, GlFormCheckbox, GlDropdownDivider } from '@gitlab/ui';
import { getParameterByName, setUrlParams, visitUrl } from '~/lib/utils/url_utility';
import { s__, __ } from '~/locale';

const i18n = {
  learnMore: __('Learn more'),
  blamePreferences: s__('Blame|Blame preferences'),
  ignoreSpecificRevs: s__('Blame|Ignore specific revisions'),
  learnToIgnore: s__('Blame|Learn to ignore specific revisions'),
};

export default {
  i18n,
  components: { GlDropdown, GlDropdownItem, GlFormCheckbox, GlDropdownDivider },
  props: {
    hasRevsFile: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      isIgnoring: getParameterByName('ignore_revs') || false,
      isLoading: false,
    };
  },
  methods: {
    toggleIgnoreRevs() {
      this.isLoading = true;
      visitUrl(setUrlParams({ ignore_revs: this.isIgnoring }));
    },
    visitDocs() {
      // TODO: link to docs page once docs is ready
    },
  },
};
</script>

<template>
  <gl-dropdown :text="$options.i18n.blamePreferences" :loading="isLoading" class="gl-m-3">
    <gl-dropdown-item v-if="!hasRevsFile">{{ $options.i18n.learnToIgnore }}</gl-dropdown-item>
    <div v-else>
      <gl-form-checkbox
        v-model="isIgnoring"
        class="gl-ml-4 gl-mt-2 gl-py-2"
        @input="toggleIgnoreRevs"
        >{{ $options.i18n.ignoreSpecificRevs }}</gl-form-checkbox
      >
      <gl-dropdown-divider />
      <gl-dropdown-item class="gl-mt-3">{{ $options.i18n.learnMore }}</gl-dropdown-item>
    </div>
  </gl-dropdown>
</template>
