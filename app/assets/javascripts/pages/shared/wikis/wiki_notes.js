import Vue from 'vue';
import NotesApp from '../../../notes/components/notes_app.vue';
import { store } from '../../../notes/stores';
import { getNotesFilterData } from '../../../notes/utils/get_notes_filter_data';
import { parseBoolean } from '../../../lib/utils/common_utils';

export default async () => {
  const el = document.getElementById('wiki-notes');
  if (!el) {
    return;
  }

  const notesFilterProps = getNotesFilterData(el);
  const { dataset } = el;
  const notesData = JSON.parse(dataset.notesData);
  const noteableData = JSON.parse(dataset.noteableData);

  notesData.noteableType = dataset.noteableType;
  notesData.noteableId = noteableData.id; // used for localstorage key, is set on each note, used to identify the note to allow for subscriptions to real time updates, sent as a target id when updating a note
  notesData.projectId = noteableData.project_id;
  notesData.notesFilter = 0; // fix this, look at notes index. Can be gotten from current user

  // noteableData.iid = 37;
  noteableData.author_id = 1; // should be the author of the wiki page,  could be added in noteableData
  noteableData.discussion_locked = parseBoolean(noteableData.discussion_locked);
  noteableData.current_user = {
    can_create_note: true,
    can_create_confidential_note: true,
    can_update: true,
    can_award_emoji: true,
  };
  noteableData.noteableType = dataset.noteableType;
  noteableData.targetType = dataset.targetType;
  const parsedUserData = JSON.parse(dataset.currentUser);

  let currentUserData = {};
  if (parsedUserData) {
    currentUserData = {
      id: parsedUserData.id,
      name: parsedUserData.name,
      username: parsedUserData.username,
      avatar_url: parsedUserData.avatar_path || parsedUserData.avatar_url,
      path: parsedUserData.path,
      can_add_timeline_events: true,
    };
  }

  store.dispatch('setNotesData', notesData);
  store.dispatch('setNoteableData', noteableData);
  store.dispatch('setUserData', currentUserData);
  store.dispatch('setTargetNoteHash', () => window.location.hash?.split('#')[1]);
  store.dispatch('fetchNotes');
  const baseUrl = window.location.origin;
  noteableData.preview_note_path = noteableData.preview_note_path.replace(baseUrl, '');

  // eslint-disable-next-line no-new
  new Vue({
    el,
    name: 'NotesRoot',
    components: {
      NotesApp,
    },
    store,
    provide: {
      showTimelineViewToggle: false, // used to turn off or on recent updates, which are gotten based on last update
      reportAbusePath: dataset.reportAbusePath,
      newCommentTemplatePath: dataset.newCommentTemplatePath,
      newCustomEmojiPath: dataset.newCustomEmojiPath,
    },
    data() {
      return {
        noteableData,
        currentUserData,
        notesData,
      };
    },
    render(createElement) {
      return createElement(NotesApp, {
        props: {
          noteableData: this.noteableData,
          userData: this.currentUserData,
          notesData: this.notesData,
          ...notesFilterProps,
        },
      });
    },
  });
};
