<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import { __, sprintf } from '~/locale';
import axios from '~/lib/utils/axios_utils';

export default {
  components: {
    GlCollapsibleListbox,
  },
  props: {
    templates: {
      type: Array,
      required: true,
    },
    format: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      selectedTemplate: null,
      searchTerm: '',
      filteredTemplatesList: [],
    };
  },
  computed: {
    templatesList() {
      return this.templates
        .filter((template) => template.format === this.format)
        .map((template) => ({
          text: template.title,
          value: `${template.path}/raw`,
        }));
    },
    toggleText() {
      const selectedTemplateLabel = this.templatesList.find(
        ({ value }) => value === this.selectedTemplate,
      )?.text;

      return selectedTemplateLabel
        ? sprintf(__('Template: %{title}'), { title: selectedTemplateLabel })
        : __('Choose a template');
    },
  },
  methods: {
    filterTemplates(searchTerm) {
      this.filteredTemplatesList = this.templatesList.filter(({ text }) =>
        text.toLowerCase().includes(searchTerm.toLowerCase()),
      );
    },
    async selectTemplate(templatePath) {
      const template = await axios.get(templatePath);
      this.$emit('input', template.data);
    },
  },
};
</script>

<template>
  <div class="wiki-template">
    <gl-collapsible-listbox
      v-model="selectedTemplate"
      :items="templatesList"
      searchable
      :toggle-text="toggleText"
      :search-placeholder="__('Search templates')"
      :no-results-text="__('No matching templates')"
      :header-text="__('Choose a template')"
      @search="filterTemplates"
      @select="selectTemplate"
    />
  </div>
</template>
