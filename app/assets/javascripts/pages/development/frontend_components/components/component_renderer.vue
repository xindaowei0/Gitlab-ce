<script>
import { s__ } from '~/locale';
// Localization helpers
const componentMapping = {
  download_dropdown__download_dropdown: () =>
    import('../../../../vue_shared/components/download_dropdown/download_dropdown.vue'),
  code_dropdown__code_dropdown_item: () =>
    import('../../../../vue_shared/components/code_dropdown/code_dropdown_item.vue'),
  code_dropdown__code_dropdown: () =>
    import('../../../../vue_shared/components/code_dropdown/code_dropdown.vue'),
  components__time_ago_tooltip: () =>
    import('../../../../vue_shared/components/time_ago_tooltip.vue'),
  projects_list__projects_list_item: () =>
    import('../../../../vue_shared/components/projects_list/projects_list_item.vue'),
  projects_list__projects_list: () =>
    import('../../../../vue_shared/components/projects_list/projects_list.vue'),
  components__file_icon: () => import('../../../../vue_shared/components/file_icon.vue'),
  components__issuable_tabs: () =>
    import('../../../../vue_shared/issuable/list/components/issuable_tabs.vue'),
  components__issuable_list_root: () =>
    import('../../../../vue_shared/issuable/list/components/issuable_list_root.vue'),
  components__issuable_bulk_edit_sidebar: () =>
    import('../../../../vue_shared/issuable/list/components/issuable_bulk_edit_sidebar.vue'),
  filtered_search_bar__filtered_search_bar_root: () =>
    import('../../../../vue_shared/components/filtered_search_bar/filtered_search_bar_root.vue'),
  markdown__toolbar_button: () =>
    import('../../../../vue_shared/components/markdown/toolbar_button.vue'),
  markdown__header: () => import('../../../../vue_shared/components/markdown/header.vue'),
  markdown__toolbar: () => import('../../../../vue_shared/components/markdown/toolbar.vue'),
  markdown__field: () => import('../../../../vue_shared/components/markdown/field.vue'),
  components__source_editor: () => import('../../../../vue_shared/components/source_editor.vue'),
  components__crud_component: () => import('../../../../vue_shared/components/crud_component.vue'),
  components__page_heading: () => import('../../../../vue_shared/components/page_heading.vue'),
  components__welcome: () => import('../../../../vue_shared/new_namespace/components/welcome.vue'),
  new_namespace__new_namespace_page: () =>
    import('../../../../vue_shared/new_namespace/new_namespace_page.vue'),
  components__legacy_container: () =>
    import('../../../../vue_shared/new_namespace/components/legacy_container.vue'),
  components__action_card: () => import('../../../../vue_shared/components/action_card.vue'),
  components__local_storage_sync: () =>
    import('../../../../vue_shared/components/local_storage_sync.vue'),
  components__panel_resizer: () => import('../../../../vue_shared/components/panel_resizer.vue'),
  markdown__editor_mode_switcher: () =>
    import('../../../../vue_shared/components/markdown/editor_mode_switcher.vue'),
  markdown__drawio_toolbar_button: () =>
    import('../../../../vue_shared/components/markdown/drawio_toolbar_button.vue'),
  markdown__markdown_editor: () =>
    import('../../../../vue_shared/components/markdown/markdown_editor.vue'),
  components__project_avatar: () => import('../../../../vue_shared/components/project_avatar.vue'),
  components__visibility_icon: () =>
    import('../../../../vue_shared/components/visibility_icon.vue'),
  components__pagination_links: () =>
    import('../../../../vue_shared/components/pagination_links.vue'),
  new_resource_dropdown__new_resource_dropdown: () =>
    import('../../../../vue_shared/components/new_resource_dropdown/new_resource_dropdown.vue'),
  tokens__base_token: () =>
    import('../../../../vue_shared/components/filtered_search_bar/tokens/base_token.vue'),
  tokens__user_token: () =>
    import('../../../../vue_shared/components/filtered_search_bar/tokens/user_token.vue'),
  components__work_item_attribute: () =>
    import('../../../../vue_shared/components/work_item_attribute.vue'),
  components__empty_result: () => import('../../../../vue_shared/components/empty_result.vue'),
  components__diff_stats_dropdown: () =>
    import('../../../../vue_shared/components/diff_stats_dropdown.vue'),
  components__awards_list: () => import('../../../../vue_shared/components/awards_list.vue'),
  components__mr_more_dropdown: () =>
    import('../../../../vue_shared/components/mr_more_dropdown.vue'),
  markdown__comment_templates_modal: () =>
    import('../../../../vue_shared/components/markdown/comment_templates_modal.vue'),
  user_select__user_select: () =>
    import('../../../../vue_shared/components/user_select/user_select.vue'),
  components__dismissible_container: () =>
    import('../../../../vue_shared/components/dismissible_container.vue'),
  components__chunk: () =>
    import('../../../../vue_shared/components/source_viewer/components/chunk.vue'),
  paginated_table_with_search_and_tabs__paginated_table_with_search_and_tabs: () =>
    import(
      '../../../../vue_shared/components/paginated_table_with_search_and_tabs/paginated_table_with_search_and_tabs.vue'
    ),
  settings__settings_block: () =>
    import('../../../../vue_shared/components/settings/settings_block.vue'),
  entity_select__entity_select: () =>
    import('../../../../vue_shared/components/entity_select/entity_select.vue'),
  entity_select__project_select: () =>
    import('../../../../vue_shared/components/entity_select/project_select.vue'),
  settings__settings_section: () =>
    import('../../../../vue_shared/components/settings/settings_section.vue'),
  components__dom_element_listener: () =>
    import('../../../../vue_shared/components/dom_element_listener.vue'),
  registry__registry_search: () =>
    import('../../../../vue_shared/components/registry/registry_search.vue'),
  components__manage_via_mr: () =>
    import('../../../../vue_shared/security_configuration/components/manage_via_mr.vue'),
  components__user_date: () => import('../../../../vue_shared/components/user_date.vue'),
  resizable_chart__skeleton_loader: () =>
    import('../../../../vue_shared/components/resizable_chart/skeleton_loader.vue'),
  components__url_sync: () => import('../../../../vue_shared/components/url_sync.vue'),
  ci_cd_analytics__ci_cd_analytics_charts: () =>
    import('../../../../vue_shared/components/ci_cd_analytics/ci_cd_analytics_charts.vue'),
  pagination__table_pagination: () =>
    import('../../../../vue_shared/components/pagination/table_pagination.vue'),
  upload_dropzone__upload_dropzone: () =>
    import('../../../../vue_shared/components/upload_dropzone/upload_dropzone.vue'),
  ci_icon__ci_icon: () => import('../../../../vue_shared/components/ci_icon/ci_icon.vue'),
  tooltip_on_truncate__tooltip_on_truncate: () =>
    import('../../../../vue_shared/components/tooltip_on_truncate/tooltip_on_truncate.vue'),
};

export default {
  provide() {
    return this.mockProvide;
  },
  props: {
    filePath: {
      type: String,
      required: true,
    },
    mockProps: {
      type: Object,
      required: true,
    },
    mockProvide: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },

  data() {
    return {
      component: null,
      errorMessage: '',
    };
  },

  async created() {
    try {
      const componentName = this.getComponentNameFromFilePath(this.filePath);
      if (componentMapping[componentName]) {
        const componentModule = await componentMapping[componentName]();
        this.component = componentModule.default || componentModule;
      } else {
        this.errorMessage = s__('debug|Component not found');
      }
    } catch (error) {
      this.$emit('update:error-message', `Failed to load component ${this.filePath}`);
    }
  },
  methods: {
    getComponentNameFromFilePath(_filePath) {
      // Extract the parent folder and file name without extension
      const parts = _filePath.split('/');
      const parentFolder = parts[parts.length - 2];
      const fileName = parts[parts.length - 1].replace('.vue', ''); // Remove .vue extension

      return `${parentFolder}__${fileName}`; // Key format
    },
  },
};
</script>

<template>
  <div>
    <h3 class="gl-mb-4 gl-font-bold">{{ s__('Debug|Rendered Component') }}</h3>
    <div v-if="errorMessage" class="gl-font-bold gl-text-warning">
      {{ errorMessage }}
    </div>
    <div v-else-if="component">
      <component :is="component" v-bind="mockProps" />
    </div>
    <div v-else class="gl-text-gray-500">
      {{ s__('Messages|Select a component to render it') }}
    </div>
  </div>
</template>
