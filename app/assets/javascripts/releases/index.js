import Vue from 'vue';
import App from './components/app.vue';
import createStore from './store';

export default () => {
  const element = document.getElementById('js-releases-page');

  return new Vue({
    el: element,
    store: createStore(),
    components: {
      App,
    },
    render(createElement) {
      return createElement('app', {
        props: {
          ...element.dataset,

          // temporary for testing
          projectMilestoneIssuesPath: '/path/to/project/milestone/issues',
          groupMilestoneIssuesPath: '/path/to/group/milestone/issues',
          projectMilestoneMergeRequestsPath: '/path/to/project/milestone/merge_requests',
          groupMilestoneMergeRequestsPath: '/path/to/group/milestone/merge_requests',
        },
      });
    },
  });
};
