<script>
import {
  GlAlert,
  GlButton,
  GlFormGroup,
  GlLink,
  GlIcon,
  GlLoadingIcon,
  GlSprintf,
  GlTooltipDirective,
  GlFormRadioGroup,
} from '@gitlab/ui';
import { createAlert } from '~/alert';
import { __, s__, n__, sprintf } from '~/locale';
import { helpPagePath } from '~/helpers/help_page_helper';
import { TYPENAME_GROUP } from '~/graphql_shared/constants';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import inboundAddGroupOrProjectCIJobTokenScope from '../graphql/mutations/inbound_add_group_or_project_ci_job_token_scope.mutation.graphql';
import inboundRemoveProjectCIJobTokenScopeMutation from '../graphql/mutations/inbound_remove_project_ci_job_token_scope.mutation.graphql';
import inboundRemoveGroupCIJobTokenScopeMutation from '../graphql/mutations/inbound_remove_group_ci_job_token_scope.mutation.graphql';
import inboundUpdateCIJobTokenScopeMutation from '../graphql/mutations/inbound_update_ci_job_token_scope.mutation.graphql';
import inboundGetCIJobTokenScopeQuery from '../graphql/queries/inbound_get_ci_job_token_scope.query.graphql';
import inboundGetGroupsAndProjectsWithCIJobTokenScopeQuery from '../graphql/queries/inbound_get_groups_and_projects_with_ci_job_token_scope.query.graphql';
import GroupsAndProjectsListbox from './groups_and_projects_listbox.vue';
import TokenAccessTable from './token_access_table.vue';

export default {
  i18n: {
    radioGroupTitle: s__('CICD|Authorized groups and projects'),
    radioGroupDescription: s__(
      `CICD|Select the groups and projects authorized to use a CI/CD job token to authenticate requests to this project. %{linkStart}Learn more%{linkEnd}.`,
    ),
    cardHeaderTitle: s__('CICD|CI/CD job token allowlist'),
    cardHeaderDescription: s__(
      `CICD|Ensure only groups and projects with members authorized to access sensitive project data are added to the allowlist.`,
    ),
    settingDisabledMessage: s__(
      'CICD|Access unrestricted, so users with sufficient permissions in this project can authenticate with a job token generated in any other project.',
    ),
    addGroupOrProject: __('Add group or project'),
    groupOrProject: s__('CICD|Group or project'),
    groupOrProjectDescription: s__(
      'CICD|Choose a group or project to authorize access into this project',
    ),
    add: __('Add'),
    cancel: __('Cancel'),
    addProjectPlaceholder: __('Pick a group or project'),
    projectsFetchError: __('There was a problem fetching the projects'),
    scopeFetchError: __('There was a problem fetching the job token scope value'),
    projectInScopeError: s__('CICD|Target project is already in the job token scope.'),
    saveButtonTitle: __('Save Changes'),
  },
  inboundJobTokenScopeOptions: [
    {
      value: false,
      text: s__('CICD|All groups and projects'),
    },
    {
      value: true,
      text: s__('CICD|Only this project and any groups and projects in the allowlist'),
    },
  ],
  components: {
    GlAlert,
    GlButton,
    GlFormGroup,
    GlLink,
    GlIcon,
    GlLoadingIcon,
    GlSprintf,
    CrudComponent,
    GroupsAndProjectsListbox,
    TokenAccessTable,
    GlFormRadioGroup,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: ['enforceAllowlist', 'fullPath'],
  apollo: {
    inboundJobTokenScopeEnabled: {
      query: inboundGetCIJobTokenScopeQuery,
      variables() {
        return {
          fullPath: this.fullPath,
        };
      },
      update({ project }) {
        return project.ciCdSettings.inboundJobTokenScopeEnabled;
      },
      result({ data }) {
        this.projectName = data?.project?.name;
      },
      error() {
        createAlert({ message: this.$options.i18n.scopeFetchError });
      },
    },
    // eslint-disable-next-line @gitlab/vue-no-undef-apollo-properties
    jobTokenAllowlists: {
      query: inboundGetGroupsAndProjectsWithCIJobTokenScopeQuery,
      manual: true,
      variables() {
        return {
          fullPath: this.fullPath,
        };
      },
      result({ data }) {
        this.projectsWithAccess = data?.project?.ciJobTokenScope?.inboundAllowlist?.nodes ?? [];
        this.groupsWithAccess = data?.project?.ciJobTokenScope?.groupsAllowlist?.nodes ?? [];
      },
      error() {
        createAlert({ message: this.$options.i18n.projectsFetchError });
      },
    },
  },
  data() {
    return {
      inboundJobTokenScopeEnabled: null,
      isUpdating: false,
      isUpdatingJobTokenScope: false,
      groupsWithAccess: [],
      projectsWithAccess: [],
      groupOrProjectPath: '',
      projectName: '',
      itemToRemove: null,
    };
  },
  computed: {
    projectCount() {
      return this.projectsWithAccess.length;
    },
    groupCount() {
      return this.groupsWithAccess.length;
    },
    groupsAndProjectsWithAccess() {
      return [...this.projectsWithAccess, ...this.groupsWithAccess];
    },
    isGroupOrProjectPathEmpty() {
      return this.groupOrProjectPath === '';
    },
    isGroupOrProjectPathInScope() {
      return this.groupsAndProjectsWithAccess.some(
        (item) => item.fullPath === this.groupOrProjectPath,
      );
    },
    ciJobTokenHelpPage() {
      return helpPagePath('ci/jobs/ci_job_token', {
        anchor: 'control-job-token-access-to-your-project',
      });
    },
    groupCountTooltip() {
      return n__('%d group has access', '%d groups have access', this.groupCount);
    },
    projectCountTooltip() {
      return n__('%d project has access', '%d projects have access', this.projectCount);
    },
  },
  methods: {
    async updateCIJobTokenScope() {
      this.isUpdating = true;

      try {
        const response = await this.$apollo.mutate({
          mutation: inboundUpdateCIJobTokenScopeMutation,
          variables: {
            input: {
              fullPath: this.fullPath,
              inboundJobTokenScopeEnabled: this.inboundJobTokenScopeEnabled,
            },
          },
        });

        const error = response.data.projectCiCdSettingsUpdate.errors[0];

        if (error) {
          this.inboundJobTokenScopeEnabled = !this.inboundJobTokenScopeEnabled;
          createAlert(error);
        } else {
          const toastMessage = sprintf(
            __("CI/CD job token permissions for '%{projectName}' were successfully updated."),
            { projectName: this.projectName },
          );
          this.$toast.show(toastMessage);
        }
      } catch (error) {
        this.inboundJobTokenScopeEnabled = !this.inboundJobTokenScopeEnabled;
        createAlert(error);
      } finally {
        this.isUpdating = false;
      }
    },
    async addGroupOrProject() {
      this.isUpdating = true;

      try {
        const response = await this.$apollo.mutate({
          mutation: inboundAddGroupOrProjectCIJobTokenScope,
          variables: {
            projectPath: this.fullPath,
            targetPath: this.groupOrProjectPath,
          },
        });

        const error = response.data.ciJobTokenScopeAddGroupOrProject.errors[0];

        if (error) {
          this.showErrorAlert(error);
        } else {
          this.refetchGroupsAndProjects();
        }
      } catch (error) {
        this.showErrorAlert(error);
      } finally {
        this.isUpdating = false;
        this.clearGroupOrProjectPath();
      }
    },
    async removeItem(item) {
      this.itemToRemove = item;

      try {
        const mutation =
          item.__typename === TYPENAME_GROUP // eslint-disable-line no-underscore-dangle
            ? inboundRemoveGroupCIJobTokenScopeMutation
            : inboundRemoveProjectCIJobTokenScopeMutation;

        const response = await this.$apollo.mutate({
          mutation,
          variables: {
            projectPath: this.fullPath,
            targetGroupPath: item.fullPath,
            targetProjectPath: item.fullPath,
          },
        });

        const error = response.data.scopeRemove.errors[0];
        if (error) {
          this.showErrorAlert(error);
        } else {
          this.refetchGroupsAndProjects();
        }
      } catch (error) {
        this.showErrorAlert(error);
      } finally {
        this.itemToRemove = null;
      }
    },
    showErrorAlert(error) {
      createAlert({ message: error.message || error });
    },
    clearGroupOrProjectPath() {
      this.groupOrProjectPath = '';
    },
    refetchGroupsAndProjects() {
      this.$apollo.queries.jobTokenAllowlists.refetch();
    },
  },
};
</script>
<template>
  <div class="gl-mt-5">
    <gl-loading-icon v-if="$apollo.queries.inboundJobTokenScopeEnabled.loading" size="md" />
    <template v-else>
      <div class="gl-font-bold">
        {{ $options.i18n.radioGroupTitle }}
      </div>
      <div class="gl-mb-3">
        <gl-sprintf :message="$options.i18n.radioGroupDescription">
          <template #link="{ content }">
            <gl-link :href="ciJobTokenHelpPage" class="inline-link" target="_blank">
              {{ content }}
            </gl-link>
          </template>
        </gl-sprintf>
      </div>
      <gl-form-radio-group
        v-if="!enforceAllowlist"
        v-model="inboundJobTokenScopeEnabled"
        :options="$options.inboundJobTokenScopeOptions"
        stacked
      />
      <gl-alert
        v-if="!inboundJobTokenScopeEnabled && !enforceAllowlist"
        variant="warning"
        class="gl-my-3"
        :dismissible="false"
        :show-icon="false"
      >
        {{ $options.i18n.settingDisabledMessage }}
      </gl-alert>

      <gl-button
        v-if="!enforceAllowlist"
        variant="confirm"
        class="gl-mt-3"
        data-testid="save-ci-job-token-scope-changes-btn"
        @click="updateCIJobTokenScope"
      >
        {{ $options.i18n.saveButtonTitle }}
      </gl-button>

      <crud-component
        :title="$options.i18n.cardHeaderTitle"
        :toggle-text="$options.i18n.addGroupOrProject"
        :description="$options.i18n.cardHeaderDescription"
        class="gl-mt-5"
        @hideForm="clearGroupOrProjectPath"
      >
        <template #count>
          <span v-gl-tooltip.d0="groupCountTooltip" data-testid="group-count">
            <gl-icon name="group" />
            {{ groupCount }}
          </span>
          <span v-gl-tooltip.d0="projectCountTooltip" class="gl-ml-2" data-testid="project-count">
            <gl-icon name="project" />
            {{ projectCount }}
          </span>
        </template>

        <template #form="{ hideForm }">
          <gl-form-group
            :label="$options.i18n.groupOrProject"
            :label-description="$options.i18n.groupOrProjectDescription"
            :state="!isGroupOrProjectPathInScope"
            :invalid-feedback="$options.i18n.projectInScopeError"
            data-testid="group-or-project-form-group"
          >
            <groups-and-projects-listbox
              v-model="groupOrProjectPath"
              :placeholder="$options.i18n.addProjectPlaceholder"
              :is-valid="!isGroupOrProjectPathInScope"
            />
          </gl-form-group>
          <div class="gl-mt-5 gl-flex gl-gap-3">
            <gl-button
              variant="confirm"
              :disabled="isGroupOrProjectPathEmpty || isGroupOrProjectPathInScope"
              data-testid="add-project-btn"
              @click="addGroupOrProject"
            >
              {{ $options.i18n.add }}
            </gl-button>
            <gl-button @click="hideForm">{{ $options.i18n.cancel }}</gl-button>
          </div>
        </template>

        <token-access-table
          :items="groupsAndProjectsWithAccess"
          :loading-item="itemToRemove"
          @removeItem="removeItem"
        />
      </crud-component>
    </template>
  </div>
</template>
