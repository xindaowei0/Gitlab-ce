<script>
import { GlModal, GlCollapsibleListbox, GlTooltipDirective as GlTooltip } from '@gitlab/ui';
import { __ } from '~/locale';
import { createAlert } from '~/alert';
import { visitUrl } from '~/lib/utils/url_utility';
import moveIssueMutation from '~/sidebar/queries/move_issue.mutation.graphql';
import searchUserProjectsToMove from '~/work_items/graphql/search_user_projects_to_move.query.graphql';

export default {
  name: 'MoveWorkItemModal',
  components: { GlModal, GlCollapsibleListbox },
  directives: {
    GlTooltip,
  },
  props: {
    visible: {
      type: Boolean,
      required: false,
      default: false,
    },
    fullPath: {
      type: String,
      required: true,
    },
    workItemIid: {
      type: String,
      required: true,
    },
    projectId: {
      type: String,
      required: true,
    },
  },
  actionCancel: {
    text: __('Cancel'),
  },
  data() {
    return {
      isModalVisible: false,
      shouldFetch: false,
      projects: [],
      selectedProjectId: null,
      noResultsText: '',
      searchTerm: '',
      moveInProgress: false,
    };
  },
  apollo: {
    projects: {
      query() {
        return searchUserProjectsToMove;
      },
      variables() {
        return {
          search: this.searchTerm,
        };
      },
      skip() {
        return !this.shouldFetch;
      },
      update(data) {
        let filteredProjects = data?.projects?.nodes;

        // Remove current project from the list as issue already belongs to it
        if (this.projectId) {
          filteredProjects = data?.projects?.nodes?.filter(
            (project) => project?.id !== this.projectId,
          );
        }

        return filteredProjects?.map((item) => ({
          value: item.id,
          text: item.name,
          nameWithNamespace: item.nameWithNamespace,
          fullPath: item.fullPath,
        }));
      },
      result() {
        if (this.projects?.length === 0) {
          this.noResultsText = __('No project found');
        }
      },
      error() {
        this.noResultsText = __('Failed to load projects');
      },
    },
  },
  computed: {
    isLoadingProjects() {
      return this.$apollo.queries.projects.loading;
    },
    listItems() {
      return [
        {
          text: __('Recently used'),
          options: this.projects,
        },
      ];
    },
    selectedProjectNamespace() {
      return this.projects?.find((project) => project?.value === this.selectedProjectId)
        ?.nameWithNamespace;
    },
    actionPrimary() {
      return {
        text: __('Move'),
        attributes: {
          variant: 'confirm',
          loading: this.moveInProgress,
          disabled: !this.selectedProjectId || this.moveInProgress,
        },
      };
    },
  },
  watch: {
    visible: {
      immediate: true,
      handler(visible) {
        this.isModalVisible = visible;
      },
    },
  },
  methods: {
    hideModal() {
      this.selectedProjectId = null;
      this.$emit('hideModal');
      this.isModalVisible = false;
    },
    onDropdownShown() {
      this.searchTerm = '';
      this.shouldFetch = true;
    },
    search(searchTerm) {
      this.searchTerm = searchTerm;
      this.shouldFetch = true;
    },
    async moveIssue() {
      this.moveInProgress = true;

      const targetProjectPath = this.projects?.find(
        (project) => project?.value === this.selectedProjectId,
      )?.fullPath;

      try {
        const { data } = await this.$apollo.mutate({
          mutation: moveIssueMutation,
          variables: {
            moveIssueInput: {
              projectPath: this.fullPath,
              iid: this.workItemIid,
              targetProjectPath,
            },
          },
        });

        if (!data.issueMove) return;

        const { errors } = data.issueMove;

        if (errors?.length > 0) {
          throw new Error(`Error moving the issue. Error message: ${errors[0].message}`);
        }

        // If move was successful, redirect to new issue page
        visitUrl(data.issueMove?.issue.webUrl);
      } catch (error) {
        createAlert({
          message: __('An error occurred while moving the issue.'),
          captureError: true,
          error,
        });
      } finally {
        this.moveInProgress = false;
        this.hideModal();
      }
    },
  },
};
</script>
<template>
  <gl-modal
    modal-id="move-work-item-modal"
    :visible="isModalVisible"
    size="sm"
    :scrollable="false"
    :title="s__('WorkItem|Move issue')"
    :aria-label="s__('WorkItem|Move issue')"
    :action-primary="actionPrimary"
    :action-cancel="$options.actionCancel"
    @primary="moveIssue"
    @canceled="hideModal"
    @hide="hideModal"
  >
    <p class="gl-mb-2 gl-font-bold">{{ __('Group/Project') }}</p>

    <gl-collapsible-listbox
      ref="dropdown"
      v-model="selectedProjectId"
      :items="listItems"
      block
      :searchable="true"
      :searching="isLoadingProjects"
      :search-placeholder="__('Search')"
      :no-results-text="noResultsText"
      :disabled="moveInProgress"
      @shown="onDropdownShown"
      @search="search"
    >
      <template #list-item="{ item }">
        <span>{{ item.text }}</span>
      </template>
    </gl-collapsible-listbox>
    <p
      v-if="!!selectedProjectId"
      class="gl-mt-2 gl-text-gray-500"
      data-testid="selected-project-namespace"
    >
      {{ selectedProjectNamespace }}
    </p>

    <p v-if="!!selectedProjectId" class="gl-text-gray-500" data-testid="child-items-warning">
      {{ __('All child items will also be moved to the selected location.') }}
    </p>
  </gl-modal>
</template>
