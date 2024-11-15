<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import fuzzaldrinPlus from 'fuzzaldrin-plus';
import { debounce } from 'lodash';
import { __, s__ } from '~/locale';
import { STORAGE_KEY } from '~/super_sidebar/constants';
import AccessorUtilities from '~/lib/utils/accessor';
import { getTopFrequentItems } from '~/super_sidebar/utils';
import namespaceGroupsForLinksWidgetQuery from '../../graphql/namespace_groups_for_links_widget.query.graphql';
import { SEARCH_DEBOUNCE, MAX_FREQUENT_PROJECTS } from '../../constants';

export default {
  components: {
    GlCollapsibleListbox,
  },
  model: {
    prop: 'selectedGroupFullPath',
    event: 'selectGroup',
  },
  props: {
    fullPath: {
      required: true,
      type: String,
    },
    currentGroupName: {
      required: false,
      type: String,
      default: '',
    },
    isGroup: {
      required: false,
      type: Boolean,
      default: false,
    },
    selectedGroupFullPath: {
      required: false,
      type: String,
      default: null,
    },
  },
  data() {
    return {
      groups: [],
      frequentGroups: [],
      searchKey: '',
      selectedGroup: null,
    };
  },
  apollo: {
    groups: {
      query() {
        return namespaceGroupsForLinksWidgetQuery;
      },
      variables() {
        return {
          fullPath: this.fullPath,
          groupSearch: this.searchKey,
        };
      },
      update(data) {
        if (!data.group) return [];
        const { id, name, avatarUrl, path, fullPath } = data.group;
        const currentGroup = {
          id,
          name,
          avatarUrl,
          path,
          fullPath,
        };
        if (data.group.descendantGroups) {
          return [currentGroup, ...data.group.descendantGroups.nodes];
        }
        return [currentGroup];
      },
      result() {
        this.selectedGroup = this.findSelectedGroup(this.selectedGroupFullPath);
      },
    },
  },
  computed: {
    groupsLoading() {
      return this.$apollo.queries.groups.loading;
    },
    dropdownToggleText() {
      if (this.selectedGroup) {
        /** When selectedGroup is fetched from localStorage
         * name_with_namespace doesn't exist. Therefore we rely on
         * namespace directly.
         * */
        return this.selectedGroup.nameWithNamespace || this.selectedGroup.namespace;
      }
      return this.selectedGroupFullPath && this.currentGroupName
        ? this.currentGroupName
        : s__('WorkItem|Select a group');
    },
    listItems() {
      const items = [];
      let frequent = [];
      if (this.frequentGroups.length > 0) {
        frequent = this.frequentGroups.map((group) => {
          return {
            text: group.name,
            value: group.webUrl.startsWith('/')
              ? group.webUrl.substring(1, group.webUrl.length)
              : group.webUrl,
            namespace: group.namespace,
          };
        });

        items.push({
          text: __('Recently used'),
          options: frequent,
        });
      }

      const frequentFullPaths = frequent.map((freq) => freq.value);

      if (this.groups.length > 0) {
        const allGroups = this.groups
          .filter((group) => {
            return !frequentFullPaths.includes(group.fullPath);
          })
          .map((group) => {
            return {
              text: group.name,
              value: group.fullPath,
              namespace: group.path,
            };
          });

        items.push({
          text: __('Groups'),
          options: allGroups,
          textSrOnly: true,
        });
      }

      return items;
    },
  },
  created() {
    this.debouncedSearch = debounce(this.handleSearch, SEARCH_DEBOUNCE);
  },
  beforeDestroy() {
    this.debouncedSearch?.cancel();
  },
  methods: {
    handleSearch(keyword) {
      this.searchKey = keyword;
      this.setFrequentGroups(keyword);
    },
    handleSelect(groupFullPath) {
      this.selectedGroup = this.findSelectedGroup(groupFullPath);
      this.$emit('selectGroup', groupFullPath);
    },
    findSelectedGroup(groupFullPath) {
      const group = this.groups.find((g) => g.fullPath === groupFullPath);
      if (group) {
        return group;
      }
      return this.groups.find((g) => {
        return `/${g.fullPath}` === groupFullPath;
      });
    },
    async handleDropdownShow() {
      this.searchKey = '';
      this.setFrequentGroups();
      await this.$nextTick();
      this.$refs.searchInputField?.focusInput?.();
    },
    setFrequentGroups(searchTerm) {
      const { current_username: currentUsername } = gon;

      if (!currentUsername) {
        this.frequentGroups = [];
        return;
      }

      const storageKey = `${currentUsername}/${STORAGE_KEY.groups}`;

      if (!AccessorUtilities.canUseLocalStorage()) {
        this.frequentGroups = [];
        return;
      }

      const storedRawItems = localStorage.getItem(storageKey);

      let storedFrequentGroups = storedRawItems ? JSON.parse(storedRawItems) : [];

      /* Filter for the current group */
      storedFrequentGroups = storedFrequentGroups.filter((item) => {
        const groupPath = this.isGroup
          ? this.fullPath
          : this.fullPath.substring(0, this.fullPath.lastIndexOf('/'));

        return Boolean(item.webUrl?.slice(1)?.startsWith(groupPath));
      });

      if (searchTerm) {
        storedFrequentGroups = fuzzaldrinPlus.filter(storedFrequentGroups, searchTerm, {
          key: ['namespace'],
        });
      }

      this.frequentGroups = getTopFrequentItems(storedFrequentGroups, MAX_FREQUENT_PROJECTS).map(
        (item) => {
          return { ...item, web_url: item.webUrl };
        },
      );
    },
    handleFrequentGroupSelection(selectedGroup) {
      this.group = this.groups.find((group) => {
        return `/${group.fullPath}` === selectedGroup.webUrl;
      });
    },
  },
};
</script>

<template>
  <gl-collapsible-listbox
    block
    searchable
    is-check-centered
    :items="listItems"
    :selected="selectedGroupFullPath"
    :toggle-text="dropdownToggleText"
    :searching="groupsLoading"
    fluid-width
    class="gl-relative"
    @search="debouncedSearch"
    @select="handleSelect"
    @shown="handleDropdownShow"
  >
    <template #list-item="{ item }">
      <div class="gl-flex gl-w-full gl-items-center">
        <span>
          <span class="gl-mr-2 gl-block"> {{ item.text }} </span>
          <span class="gl-block gl-text-secondary"> {{ item.namespace }} </span>
        </span>
      </div>
    </template>
  </gl-collapsible-listbox>
</template>
