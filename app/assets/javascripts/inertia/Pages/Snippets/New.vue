<template>
  <Layout :sidebarData="sidebarData">
    <Head title="New snippet" />
    <h1>New snippet</h1>
    <SnippetsEdit
      :markdownPreviewPath="'/'"
      :markdownDocsPath="'/'"
      :visibilityHelpLink="'/'"
      :projectPath="'/'"
      :snippetGid="'123'"
    />
  </Layout>
</template>

<script>
import Layout from '../Layout.vue';
import { Head } from '@inertiajs/vue2';
import SnippetsEdit from '~/snippets/components/edit.vue';

import {
  VISIBILITY_LEVEL_PRIVATE_STRING,
  VISIBILITY_LEVELS_INTEGER_TO_STRING,
} from '~/visibility_level/constants';

export default {
  provide: {
    snippetGid: null,
    visibilityLevels: [10], //JSON.parse(visibility_levels),
    selectedLevel: 10,
    // VISIBILITY_LEVELS_INTEGER_TO_STRING[selected_level] ?? VISIBILITY_LEVEL_PRIVATE_STRING,
  },
  components: {
    Head,
    Layout,
    SnippetsEdit,
  },
  props: {
    visibility_levels: { type: Array, required: true },
    selected_level: { type: Number, required: true },
    snippet_gid: { type: String, required: true },
    sidebarData: {
      type: Object,
      required: true,
    },
  },
};
</script>
