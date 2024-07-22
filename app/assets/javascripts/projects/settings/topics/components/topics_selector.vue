<script>
import {
  GlCollapsibleListbox,
  GlButton,
  GlFormGroup,
  GlLink,
  GlSprintf,
  GlFormInput,
} from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { __, s__ } from '~/locale';
import searchProjectTopics from '~/graphql_shared/queries/project_topics_search.query.graphql';

const mapItemToListboxFormat = (item) => ({ ...item, text: item.name, value: item.name });

export default {
  components: {
    GlCollapsibleListbox,
    GlButton,
    GlFormGroup,
    GlLink,
    GlSprintf,
    GlFormInput,
  },
  i18n: {
    none: __('None'),
    topicsTitle: s__('ProjectSettings|Topics'),
    topicsHelpText: s__(
      'ProjectSettings|Topics are publicly visible even on private projects. Do not include sensitive information in topic names. %{linkStart}Learn more%{linkEnd}.',
    ),
    assignTopics: s__('ProjectSettings|Assign topics'),
    createProjectTopic: s__('ProjectSettings|Create project topic'),
    save: s__('ProjectSettings|Add topic'),
    cancel: __('Cancel'),
    searchPlaceholder: s__('ProjectSettings|Search topics'),
    newTopicName: s__('ProjectSettings|New topic name'),
    nothingFound: s__('ProjectSettings|Nothing found…'),
  },
  props: {
    selected: {
      type: Array,
      required: false,
      default: () => [],
    },
  },
  apollo: {
    topics: {
      query: searchProjectTopics,
      variables() {
        return {
          search: this.search,
        };
      },
      update(data) {
        return data.topics?.nodes.map(mapItemToListboxFormat) || [];
      },
      debounce: 250,
    },
  },
  data() {
    return {
      creating: false,
      newTopicName: '',
      topics: [],
      selectedItems: this.selected,
      search: '',
    };
  },
  computed: {
    loading() {
      return this.$apollo.queries.topics.loading;
    },
    placeholderText() {
      return this.selectedItems.length ? this.selectedItems.join(', ') : this.$options.i18n.none;
    },
    topicsHelpUrl() {
      return helpPagePath('user/project/project_topics');
    },
  },
  methods: {
    setCreating(val) {
      this.newTopicName = '';
      this.creating = val;
    },
    createNewTopic() {
      const topics = [...new Set(this.selectedItems.concat([this.newTopicName]))];
      this.topics.push(mapItemToListboxFormat({ name: this.newTopicName }));

      this.onTopicSelect(topics);
      this.setCreating(false);
    },
    onTopicSearch(searchTerm) {
      this.search = searchTerm;
    },
    onTopicSelect(topics) {
      this.selectedItems = topics;
      this.$emit('update', topics);
    },
  },
};
</script>
<template>
  <gl-form-group id="project_topics" :label="$options.i18n.topicsTitle" class="!gl-mb-0">
    <gl-collapsible-listbox
      v-if="!creating"
      :items="topics"
      :searching="loading"
      :search-placeholder="$options.i18n.searchPlaceholder"
      :header-text="$options.i18n.assignTopics"
      :toggle-text="placeholderText"
      :selected="selectedItems"
      :no-results-text="$options.i18n.nothingFound"
      block
      multiple
      searchable
      fluid-width
      @search="onTopicSearch"
      @select="onTopicSelect"
    >
      <template #footer>
        <div>
          <gl-button category="tertiary" block class="!gl-justify-start" @click="setCreating(true)">
            {{ $options.i18n.createProjectTopic }}
          </gl-button>
        </div>
      </template>
    </gl-collapsible-listbox>

    <div v-else>
      <gl-form-input
        v-model="newTopicName"
        :placeholder="$options.i18n.newTopicName"
        class="gl-mb-3"
      />
      <div>
        <gl-button
          :disabled="!newTopicName"
          variant="confirm"
          class="gl-mr-3"
          @click.prevent="createNewTopic"
          >{{ $options.i18n.save }}</gl-button
        >
        <gl-button @click="setCreating(false)">{{ $options.i18n.cancel }}</gl-button>
      </div>
    </div>

    <template #description>
      <gl-sprintf :message="$options.i18n.topicsHelpText">
        <template #link="{ content }">
          <gl-link :href="topicsHelpUrl" target="_blank">{{ content }}</gl-link>
        </template>
      </gl-sprintf>
    </template>
  </gl-form-group>
</template>
