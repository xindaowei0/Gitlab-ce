<script>
import { GlButton, GlCollapsibleListbox } from '@gitlab/ui';
import workItemDescriptionTemplates from '../graphql/client/work_item_description_templates.query.graphql';

export default {
  components: {
    GlButton,
    GlCollapsibleListbox,
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      selectedTemplate: '',
      descriptionTemplates: [],
    };
  },
  apollo: {
    descriptionTemplates: {
      query: workItemDescriptionTemplates,
      variables() {
        return {
          fullPath: this.fullPath,
          includeContent: false,
        };
      },
      update(data) {
        return data?.workItemDescriptionTemplates || [];
      },
    },
  },
  computed: {
    descriptionTemplateItems() {
      return this.descriptionTemplates.map((item) => ({
        value: item.id,
        text: item.name,
      }));
    },
  },
  methods: {
    changeTemplate(event) {
      this.selectedTemplate = event;
      this.$emit('changeTemplate', event);
    },
  },
};
</script>
<template>
  <gl-collapsible-listbox
    block
    searchable
    :selected="selectedTemplate"
    :toggle-text="__('Choose a template')"
    :items="descriptionTemplateItems"
    @select="changeTemplate"
  >
    <template #list-item="{ item }">
      <span>{{ item.text }}</span>
    </template>
    <template #footer>
      <gl-button> {{ __('No template') }}</gl-button>
      <gl-button> {{ __('Reset template') }}</gl-button>
    </template>
  </gl-collapsible-listbox>
</template>
