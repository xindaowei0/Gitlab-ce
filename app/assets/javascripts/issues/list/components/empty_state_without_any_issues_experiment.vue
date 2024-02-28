<script>
import { GlButton, GlModalDirective, GlCard, GlIcon } from '@gitlab/ui';
import { visitUrl } from '~/lib/utils/url_utility';
import { TYPE_ISSUE } from '~/issues/constants';
import { helpPagePath } from '~/helpers/help_page_helper';
import IssuableByEmail from '~/issuable/components/issuable_by_email.vue';
import CsvImportModal from '~/issuable/components/csv_import_modal.vue';
import { i18n } from '../constants';

export default {
  i18n,
  issuesHelpPagePath: helpPagePath('user/project/issues/index'),
  components: {
    GlButton,
    GlCard,
    GlIcon,
    IssuableByEmail,
    CsvImportModal,
  },
  directives: {
    GlModal: GlModalDirective,
  },
  inject: {
    jiraIntegrationPath: {
      default: null,
    },
    newIssuePath: {
      default: null,
    },
    showNewIssueLink: {
      default: false,
    },
    showImportButton: {
      default: false,
    },
    canEdit: {
      default: false,
    },
    projectImportJiraPath: {
      default: null,
    },
  },
  props: {
    showCsvButtons: {
      type: Boolean,
      required: false,
      default: false,
    },
    showIssuableByEmail: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    importModalId() {
      return `${TYPE_ISSUE}-import-modal`;
    },
  },
  methods: {
    visitUrl,
  },
};
</script>

<template>
  <div class="gl-text-center empty-state">
    <iframe
      width="350"
      height="197"
      src="https://www.youtube-nocookie.com/embed/-4SGhGpwZDY?si=Ym-29hpY22cgdGdH"
      title="Create an Issue - The basics"
      frameborder="0"
      allow="accelerometer; encrypted-media; gyroscope;"
      sandbox="allow-scripts allow-same-origin allow-presentation"
      data-testid="create-an-issue-iframe-video"
      allowfullscreen
    ></iframe>

    <h1 class="gl-font-size-h-display gl-max-w-75 gl-m-auto gl-pt-8">
      {{ $options.i18n.noIssuesTitle }}
    </h1>

    <p class="gl-max-w-75 gl-m-auto gl-py-4">
      {{
        __(
          'With issues you can discuss the implementation of an idea, track tasks and work status, elaborate on code implementations, and accept feature proposals, questions, support requests, or bug reports.',
        )
      }}
    </p>

    <div
      class="gl-display-flex gl-flex-direction-column gl-sm-flex-direction-row gl-justify-content-center gl-gap-2"
    >
      <gl-button
        v-if="showNewIssueLink"
        :href="newIssuePath"
        variant="confirm"
        data-testid="empty-state-new-issue-btn"
      >
        {{ __('Create a new issue') }}
      </gl-button>

      <issuable-by-email
        v-if="showIssuableByEmail"
        variant="default"
        :text="__('Email a new issue')"
      />
    </div>

    <div class="gl-display-flex gl-flex-direction-column gl-gap-6 gl-max-w-88 gl-mx-auto gl-pt-9">
      <div
        class="gl-display-flex gl-flex-direction-column gl-sm-flex-direction-row gl-justify-content-center gl-gap-6"
      >
        <gl-card v-if="showCsvButtons && showImportButton" class="gl-text-left gl-hover-bg-blue-50">
          <div class="gl-display-flex gl-gap-4">
            <div class="gl-display-flex gl-my-auto gl-bg-blue-100 gl-rounded-full gl-w-8 gl-h-8">
              <gl-icon class="gl-display-flex gl-m-auto" name="download" />
            </div>

            <div class="gl-w-31">
              <p class="gl-heading-4 gl-mb-1!">{{ __('Import existing issues') }}</p>

              <csv-import-modal :modal-id="importModalId" />

              <gl-button
                v-gl-modal="importModalId"
                class="gl-ml-0! gl-mb-0!"
                data-testid="empty-state-import-csv-btn"
              >
                {{ __('Import CSV') }}
              </gl-button>

              <gl-button
                v-if="canEdit"
                class="gl-mb-0!"
                :href="projectImportJiraPath"
                data-testid="empty-state-import-jira-btn"
              >
                {{ __('Import from Jira') }}
              </gl-button>
            </div>
          </div>
        </gl-card>

        <div class="gl-hover-cursor-pointer" @click="visitUrl($options.issuesHelpPagePath)">
          <gl-card
            class="gl-h-13 gl-text-left gl-justify-content-center gl-hover-bg-blue-50 gl-hover-text-blue-600"
          >
            <div class="gl-display-flex gl-gap-4">
              <div class="gl-display-flex gl-my-auto gl-bg-blue-100 gl-rounded-full gl-w-8 gl-h-8">
                <gl-icon
                  class="gl-display-flex gl-m-auto gl-text-gray-900"
                  name="issue-type-issue"
                />
              </div>

              <div class="gl-w-31">
                <p class="gl-heading-4 gl-mb-1!">
                  {{ __('Learn more about issues') }}
                  <gl-icon class="gl-display-inline gl-ml-2" name="arrow-right" />
                </p>

                <span class="gl-text-gray-900">{{ __('Read our documentation') }}</span>
              </div>
            </div>
          </gl-card>
        </div>
      </div>

      <div
        class="gl-display-flex gl-flex-direction-column gl-sm-flex-direction-row gl-justify-content-center gl-hover-cursor-pointer"
        @click="visitUrl(jiraIntegrationPath)"
      >
        <gl-card class="gl-h-13 gl-text-left gl-hover-bg-blue-50 gl-hover-text-blue-600">
          <div class="gl-display-flex gl-gap-4">
            <div class="gl-display-flex gl-my-auto gl-bg-blue-100 gl-rounded-full gl-w-8 gl-h-8">
              <gl-icon class="gl-display-flex gl-m-auto gl-text-gray-900" name="api" />
            </div>

            <div class="gl-w-31">
              <p class="gl-heading-4 gl-mb-1!">
                {{ __('Enable Jira integration') }}
                <gl-icon class="gl-display-inline gl-ml-2" name="arrow-right" />
              </p>

              <span class="gl-text-gray-900">
                {{ __('This feature is only available on paid plans.') }}
              </span>
            </div>
          </div>
        </gl-card>
      </div>
    </div>
  </div>
</template>
