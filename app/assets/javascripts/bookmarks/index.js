import Vue from 'vue';
import BookmarksApp from './components/bookmarks_app.vue';

export default () => {
  const el = document.getElementById('js-bookmarks-app-root');

  if (!el) {
    return false;
  }

  return new Vue({
    el,
    render(createElement) {
      return createElement(BookmarksApp);
    },
  });
};
