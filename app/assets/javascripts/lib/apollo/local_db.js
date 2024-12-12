/* eslint-disable @gitlab/require-i18n-strings */
import Dexie from 'dexie';

export const db = new Dexie('GLLocalCache');
db.version(2).stores({
  pages: 'url, timestamp',
  queries: '',
  project: 'id',
  group: 'id',
  usercore: 'id',
  issue: 'id, state, title',
  mergerequest: 'id, state, title',
  mergerequestauthor: 'id',
  mergerequestreviewer: 'id',
  mergerequestassignee: 'id',
  label: 'id, title',
  milestone: 'id',
});
