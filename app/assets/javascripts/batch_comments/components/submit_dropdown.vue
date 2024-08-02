<script>
import { GlButton, GlForm, GlFormRadioGroup, GlDrawer } from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapGetters, mapActions, mapState } from 'vuex';
import { __ } from '~/locale';
import { createAlert } from '~/alert';
import MarkdownEditor from '~/vue_shared/components/markdown/markdown_editor.vue';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { scrollToElement } from '~/lib/utils/common_utils';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { fetchPolicies } from '~/lib/graphql';
import { CLEAR_AUTOSAVE_ENTRY_EVENT } from '~/vue_shared/constants';
import markdownEditorEventHub from '~/vue_shared/components/markdown/eventhub';
import { trackSavedUsingEditor } from '~/vue_shared/components/markdown/tracking';
import userCanApproveQuery from '../queries/can_approve.query.graphql';
import DraftsCount from './drafts_count.vue';
import PreviewDropdown from './preview_dropdown.vue';

export default {
  apollo: {
    userPermissions: {
      fetchPolicy: fetchPolicies.NETWORK_ONLY,
      query: userCanApproveQuery,
      variables() {
        return {
          projectPath: this.projectPath.replace(/^\//, ''),
          iid: `${this.getNoteableData.iid}`,
        };
      },
      update: (data) => data.project?.mergeRequest?.userPermissions,
      skip() {
        return !this.isDrawerOpen;
      },
    },
  },
  components: {
    GlButton,
    GlForm,
    GlFormRadioGroup,
    GlDrawer,
    DraftsCount,
    PreviewDropdown,
    MarkdownEditor,
    ApprovalPassword: () => import('ee_component/batch_comments/components/approval_password.vue'),
    SummarizeMyReview: () =>
      import('ee_component/batch_comments/components/summarize_my_review.vue'),
  },
  inject: {
    canSummarize: { default: false },
  },
  data() {
    return {
      isDrawerOpen: false,
      showSummaryComment: false,
      isSubmitting: false,
      noteData: {
        noteable_type: '',
        noteable_id: '',
        note: '',
        approve: false,
        approval_password: '',
        reviewer_state: 'reviewed',
      },
      formFieldProps: {
        id: 'review-note-body',
        name: 'review[note]',
        placeholder: __('Write a comment or drag your files here…'),
        'aria-label': __('Comment'),
        'data-testid': 'comment-textarea',
      },
      userPermissions: {},
    };
  },
  computed: {
    ...mapGetters(['getNotesData', 'getNoteableData', 'noteableType', 'getCurrentUserLastNote']),
    ...mapGetters('batchComments', ['draftsCount']),
    ...mapState('diffs', ['projectPath']),
    autocompleteDataSources() {
      return gl.GfmAutoComplete?.dataSources;
    },
    autosaveKey() {
      return `submit_review_dropdown/${this.getNoteableData.id}`;
    },
    radioGroupOptions() {
      return [
        {
          html: [
            __('Comment'),
            `<p class="help-text">
              ${__('Submit general feedback without explicit approval.')}
            </p>`,
          ].join('<br />'),
          value: 'reviewed',
        },
        {
          html: [
            __('Request changes'),
            `<p class="help-text">
              ${__('Submit feedback that should be addressed before merging.')}
            </p>`,
          ].join('<br />'),
          value: 'requested_changes',
        },
        {
          html: [
            __('Approve'),
            `<p class="help-text">
              ${__('Submit feedback and approve these changes.')}
            </p>`,
          ].join('<br />'),
          value: 'approved',
          disabled: !this.userPermissions.canApprove,
        },
      ];
    },
    getDrawerHeaderHeight() {
      if (!this.isDrawerOpen) return '0';
      return getContentWrapperHeight();
    },
  },
  watch: {
    isDrawerOpen(val) {
      if (!val) {
        this.userPermissions = {};
      }
    },
  },
  mounted() {
    this.noteData.noteable_type = this.noteableType;
    this.noteData.noteable_id = this.getNoteableData.id;
    this.fetchDrafts();
  },
  methods: {
    ...mapActions('batchComments', ['publishReview', 'clearDrafts', 'fetchDrafts']),
    async submitReview() {
      this.isSubmitting = true;
      if (this.userLastNoteWatcher) this.userLastNoteWatcher();

      trackSavedUsingEditor(this.$refs.markdownEditor.isContentEditorActive, 'MergeRequest_review');

      try {
        const { note, reviewer_state: reviewerState } = this.noteData;

        await this.publishReview(this.noteData);

        markdownEditorEventHub.$emit(CLEAR_AUTOSAVE_ENTRY_EVENT, this.autosaveKey);

        this.noteData.note = '';
        this.noteData.reviewer_state = 'reviewed';
        this.noteData.approval_password = '';

        if (note) {
          this.userLastNoteWatcher = this.$watch(
            'getCurrentUserLastNote',
            () => {
              if (note) {
                window.location.hash = `note_${this.getCurrentUserLastNote.id}`;
              }

              window.mrTabs?.tabShown('show');

              setTimeout(() => {
                scrollToElement(document.getElementById(`note_${this.getCurrentUserLastNote.id}`));

                this.clearDrafts();
              });

              this.userLastNoteWatcher();
            },
            { deep: true },
          );
        } else {
          if (reviewerState === 'approved') {
            window.mrTabs?.tabShown('show');
          }

          this.clearDrafts();
        }
      } catch (e) {
        if (e.data?.message) {
          createAlert({ message: e.data.message, captureError: true });
        }

        this.isSubmitting = false;
      }
    },
    updateNote(note) {
      this.noteData.note = note;
    },
  },
  restrictedToolbarItems: ['full-screen'],
  DRAWER_Z_INDEX,
};
</script>

<template>
  <div v-if="draftsCount" class="gl-ml-3">
    <gl-button variant="confirm" category="primary" @click="isDrawerOpen = !isDrawerOpen">
      {{ __('Pending review') }}
      <drafts-count />
    </gl-button>
    <gl-drawer
      :open="isDrawerOpen"
      :header-height="getDrawerHeaderHeight"
      :z-index="$options.DRAWER_Z_INDEX"
      @close="isDrawerOpen = false"
    >
      <template #title>
        <h2 class="gl-font-size-h2 gl-mt-0 gl-mb-0 gl-leading-24">
          {{ __('Pending review') }}
        </h2>
      </template>
      <template #default>
        <gl-form
          class="gl-p-4 gl-border-b-0"
          data-testid="submit-gl-form"
          @submit.prevent="submitReview"
        >
          <div class="gl-display-flex gl-mb-4 gl-align-items-center">
            <label for="review-status" class="gl-mb-0">
              {{ __('Review status') }}
            </label>
          </div>
          <gl-form-radio-group
            v-model="noteData.reviewer_state"
            :options="radioGroupOptions"
            class="gl-mt-4"
            name="review-status"
            data-testid="reviewer_states"
          />
          <approval-password
            v-if="userPermissions.canApprove && getNoteableData.require_password_to_approve"
            v-show="noteData.reviewer_state === 'approved'"
            v-model="noteData.approval_password"
            class="gl-mt-3"
            data-testid="approve_password"
          />
          <gl-button
            v-if="!showSummaryComment"
            icon="plus"
            category="tertiary"
            size="small"
            variant="confirm"
            class="gl-mt-3"
            @click="showSummaryComment = true"
          >
            {{ __('Add summary comment') }}
          </gl-button>
          <template v-if="showSummaryComment">
            <div class="gl-display-flex gl-mt-3 gl-mb-4 gl-align-items-center">
              <label for="review-note-body" class="gl-mb-0">
                {{ __('Summary comment (optional)') }}
              </label>
              <summarize-my-review
                v-if="canSummarize"
                :id="getNoteableData.id"
                class="gl-ml-auto"
                @input="updateNote"
              />
            </div>
            <div class="common-note-form gfm-form">
              <markdown-editor
                ref="markdownEditor"
                v-model="noteData.note"
                class="js-no-autosize"
                :is-submitting="isSubmitting"
                :render-markdown-path="getNoteableData.preview_note_path"
                :markdown-docs-path="getNotesData.markdownDocsPath"
                :form-field-props="formFieldProps"
                enable-autocomplete
                :autocomplete-data-sources="autocompleteDataSources"
                :disabled="isSubmitting"
                :restricted-tool-bar-items="$options.restrictedToolbarItems"
                :force-autosize="false"
                :autosave-key="autosaveKey"
                supports-quick-actions
                @input="$emit('input', $event)"
                @keydown.meta.enter="submitReview"
                @keydown.ctrl.enter="submitReview"
              />
            </div>
          </template>
          <div class="gl-display-flex gl-justify-content-start gl-mt-4">
            <gl-button
              :loading="isSubmitting"
              variant="confirm"
              type="submit"
              class="js-no-auto-disable"
              data-testid="submit-review-button"
            >
              {{ __('Submit review') }}
            </gl-button>
          </div>
        </gl-form>
        <preview-dropdown />
      </template>
    </gl-drawer>
  </div>
</template>
