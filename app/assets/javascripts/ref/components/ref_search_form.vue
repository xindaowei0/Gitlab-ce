<script>
import { GlFormInputGroup, GlCollapsibleListbox, GlButton, GlFormInput } from '@gitlab/ui';
import { __ } from '~/locale';

export const i18n = {
  textInputLabel: __('Enter a Git revision'),
  searchButtonLabel: __('Search revision and rerender the graph'),
};

export default {
  i18n,
  components: {
    GlFormInputGroup,
    GlCollapsibleListbox,
    GlFormInput,
    GlButton,
  },
  props: {
    networkPath: {
      type: String,
      required: true,
    },
  },
  data() {
    // Get the initial selected option from URL params
    // 1 = "Display up to revision", 0 = "Display full history"
    const urlParams = new URLSearchParams(window.location.search);
    const hasFilterRef = urlParams.get('filter_ref') === '1';

    return {
      searchSha: urlParams.get('extended_sha1') || '',
      selectedOptionIndex: hasFilterRef ? 1 : 0,
    };
  },
  computed: {
    displaySelectOptions() {
      return [
        { text: __('Display full history'), value: 0 },
        { text: __('Display up to revision'), value: 1 },
      ];
    },
  },
  methods: {
    submitForm() {
      const url = new URL(this.networkPath, window.location.origin);

      if (this.searchSha) {
        url.searchParams.set('extended_sha1', this.searchSha);
      } else {
        url.searchParams.delete('extended_sha1');
      }

      // Set filter_ref parameter based on the selected option
      if (this.selectedOptionIndex === 1) {
        // "Display up to revision" is selected
        url.searchParams.set('filter_ref', '1');
      } else {
        url.searchParams.delete('filter_ref');
      }

      window.location.href = url.toString();
    },
  },
};
</script>
<template>
  <form class="network-form" @submit.prevent="submitForm">
    <gl-form-input-group ref="formInputGroup" class="gl-max-w-62">
      <gl-form-input
        v-model="searchSha"
        :placeholder="`${$options.i18n.textInputLabel}...`"
        :aria-label="$options.i18n.textInputLabel"
      />
      <template #prepend>
        <label id="select-display-option-label" class="gl-sr-only">{{
          __('Select display option')
        }}</label>
        <gl-collapsible-listbox
          v-model="selectedOptionIndex"
          :items="displaySelectOptions"
          toggle-aria-labelled-by="select-display-option-label"
          toggle-class="!gl-rounded-tr-none !gl-rounded-br-none"
        />
      </template>
      <template #append>
        <gl-button
          variant="default"
          type="submit"
          icon="search"
          :aria-label="$options.i18n.searchButtonLabel"
        />
      </template>
    </gl-form-input-group>
  </form>
</template>
