<script>
import { renderGFM } from '~/behaviors/markdown/render_gfm';
import { convertToGraphQLId } from '~/graphql_shared/utils';
import { TYPENAME_NOTE } from '~/graphql_shared/constants';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import SafeHtml from '~/vue_shared/directives/safe_html';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import noteQuery from '../graphql/note.query.graphql';
import NoteEditedText from './note_edited_text.vue';
import NoteableNote from './noteable_note.vue';

export default {
  components: {
    NoteEditedText,
    NoteableNote,
  },
  directives: {
    SafeHtml,
  },
  mixins: [timeagoMixin, glFeatureFlagMixin()],
  props: {
    url: {
      type: String,
      required: false,
      default: window.location.href,
    },
  },
  data() {
    return {
      note: {},
      noteHtml: '',
      hidden: false,
    };
  },
  computed: {
    showNote() {
      return this.note.id && !this.hidden && !this.isSyntheticNote;
    },
    urlHash() {
      return this.url.split('#')[1] || '';
    },
    noteId() {
      const [, noteId] = this.urlHash.match(/note_([0-9]+)/) || [];
      return noteId || '';
    },
    noteSha() {
      const [, noteSha] = this.urlHash.match(/note_([a-f0-9]{40})/) || [];
      return noteSha || '';
    },
    isSyntheticNote() {
      return Boolean(this.noteSha);
    },
    isInternalNote() {
      return this.note.internal;
    },
  },
  mounted() {
    if (this.isSyntheticNote) {
      this.fallback();
    }
  },
  methods: {
    async renderGfm() {
      try {
        this.noteHtml = this.note.body_html;
        await this.$nextTick();
        renderGFM(this.$refs.noteBody.$el);
      } catch {
        this.fallback();
      }
    },
    fallback() {
      this.hidden = true;
    },
  },
  apollo: {
    note: {
      skip() {
        return !this.glFeatures.instantNotes || !this.noteId || this.isSyntheticNote;
      },
      query: noteQuery,
      variables() {
        return {
          id: convertToGraphQLId(TYPENAME_NOTE, this.noteId),
        };
      },
      result(result) {
        if (result?.errors?.length > 0) {
          Sentry.captureException(result.errors[0].message);
          this.fallback();
        }

        if (!result?.data?.note) {
          this.fallback();
        }
        this.renderGfm();
      },
      error(error) {
        Sentry.captureException(error);
        this.fallback();
      },
    },
  },
};
</script>

<template>
  <div v-if="glFeatures.instantNotes && showNote">
    <noteable-note :id="`note_${noteId}`" :note="note" :show-reply-button="false">
      <template #note-body>
        <div ref="noteBody" class="note-body">
          <div v-safe-html:[$options.safeHtmlConfig]="noteHtml" class="note-text md"></div>
          <note-edited-text
            v-if="note.last_edited_by"
            :edited-at="note.last_edited_at"
            :edited-by="note.last_edited_by"
            :action-text="__('Edited')"
            class="note_edited_ago"
          />
        </div>
      </template>
    </noteable-note>
  </div>
</template>
