<script>
import { GlFormGroup, GlFormCheckbox, GlFormInput, GlFormTextarea } from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapGetters } from 'vuex';

export default {
  name: 'JiraVerificationFields',
  components: {
    GlFormGroup,
    GlFormCheckbox,
    GlFormInput,
    GlFormTextarea,
  },
  props: {
    initialJiraCheckEnabled: {
      type: Boolean,
      required: false,
      default: false,
    },
    initialJiraExistsCheckEnabled: {
      type: Boolean,
      required: false,
      default: false,
    },
    initialJiraAssigneeCheckEnabled: {
      type: Boolean,
      required: false,
      default: false,
    },
    initialJiraStatusCheckEnabled: {
      type: Boolean,
      required: false,
      default: false,
    },
    initialJiraAllowedStatusesAsString: {
      type: String,
      required: false,
      default: '',
    },
    isPremium: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      jiraCheckEnabled: this.initialJiraCheckEnabled, // Use the initial value
      jiraExistsCheckEnabled: this.initialJiraExistsCheckEnabled,
      jiraAssigneeCheckEnabled: this.initialJiraAssigneeCheckEnabled,
      jiraStatusCheckEnabled: this.initialJiraStatusCheckEnabled,
      jiraAllowedStatusesAsString: this.initialJiraAllowedStatusesAsString,
    };
  },
  computed: {
    ...mapGetters(['isInheriting']),

    isDisabled() {
      return this.isInheriting;
    },
  },
};
</script>

<template>
  <div>
    <!-- Use the actual jiraCheckEnabled value -->
    <input name="integration[jira_check_enabled]" type="hidden" :value="jiraCheckEnabled || false" />
    <gl-form-checkbox
      v-model="jiraCheckEnabled"
      :disabled="isDisabled"
      data-testid="jira-check-enabled-checkbox"
    >
      {{ s__('JiraService|Enable Jira verification') }}
      <template #help>
        {{
          s__(
            'JiraService|Verify Jira issues referenced in commit messages exist before allowing the push.',
          )
        }}
      </template>
    </gl-form-checkbox>

    <div v-if="jiraCheckEnabled" class="gl-mt-3 gl-pl-6">
      <input
        name="integration[jira_exists_check_enabled]"
        type="hidden"
        :value="jiraExistsCheckEnabled || false"
      />
      <gl-form-checkbox
        v-model="jiraExistsCheckEnabled"
        :disabled="isDisabled"
        data-testid="jira-exists-check-enabled-checkbox"
      >
        {{ s__('JiraService|Check issue exists') }}
        <template #help>
          {{
            s__(
              'JiraService|Verify the Jira issues referenced in commit messages exist in Jira.',
            )
          }}
        </template>
      </gl-form-checkbox>

      <input
        name="integration[jira_assignee_check_enabled]"
        type="hidden"
        :value="jiraAssigneeCheckEnabled || false"
      />
      <gl-form-checkbox
        v-model="jiraAssigneeCheckEnabled"
        :disabled="isDisabled"
        class="gl-mt-3"
        data-testid="jira-assignee-check-enabled-checkbox"
      >
        {{ s__('JiraService|Check assignee') }}
        <template #help>
          {{
            s__(
              'JiraService|Verify the committer is the assignee of the Jira issues referenced in commit messages.',
            )
          }}
        </template>
      </gl-form-checkbox>

      <input
        name="integration[jira_status_check_enabled]"
        type="hidden"
        :value="jiraStatusCheckEnabled || false"
      />
      <gl-form-checkbox
        v-model="jiraStatusCheckEnabled"
        :disabled="isDisabled"
        class="gl-mt-3"
        data-testid="jira-status-check-enabled-checkbox"
      >
        {{ s__('JiraService|Check issue status') }}
        <template #help>
          {{
            s__(
              'JiraService|Verify the status of Jira issues referenced in commit messages.',
            )
          }}
        </template>
      </gl-form-checkbox>

      <gl-form-group
        v-if="jiraStatusCheckEnabled"
        :label="s__('JiraService|Allowed statuses')"
        label-for="service_jira_allowed_statuses_as_string"
        :description="s__('JiraService|Comma-separated list of allowed Jira issue statuses.')"
        class="gl-mt-3 gl-pl-6"
        data-testid="jira-allowed-statuses"
      >
        <gl-form-textarea
          id="service_jira_allowed_statuses_as_string"
          v-model="jiraAllowedStatusesAsString"
          name="integration[jira_allowed_statuses_as_string]"
          data-testid="jira-allowed-statuses-field"
          :placeholder="s__('JiraService|Ready, In Progress, Review')"
          :readonly="isDisabled"
        />
      </gl-form-group>
    </div>
  </div>
</template>