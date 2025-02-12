<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import { setUrlParams, visitUrl } from '~/lib/utils/url_utility';

export default {
  name: 'BackgroundMigrationsDatabaseListbox',
  components: {
    GlCollapsibleListbox,
  },
  props: {
    databases: {
      type: Array,
      required: true,
    },
    selectedDatabase: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      selected: this.selectedDatabase,
    };
  },
  methods: {
    selectDatabase(database) {
      visitUrl(setUrlParams({ database }));
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-grow gl-items-center gl-justify-end">
    <gl-collapsible-listbox
      v-model="selected"
      :items="databases"
      placement="bottom-end"
      :toggle-text="selectedDatabase"
      header-text="Select Database"
      @select="selectDatabase"
    />
  </div>
</template>
