import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import TopicsSelector from './components/topics_selector.vue';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export default () => {
  const el = document.querySelector('.js-topics-selector');

  if (!el) return null;

  const { hiddenInputId } = el.dataset;
  const hiddenInput = document.getElementById(hiddenInputId);

  const selected = hiddenInput.value ? hiddenInput.value.split(/,\s*/).map((topic) => topic) : [];

  return new Vue({
    el,
    apolloProvider,
    render(createElement) {
      return createElement(TopicsSelector, {
        props: {
          selected,
        },
        on: {
          update(topics) {
            hiddenInput.value = topics;
            // Dispatch `input` event so form submit button becomes active
            hiddenInput.dispatchEvent(
              new Event('input', {
                bubbles: true,
                cancelable: true,
              }),
            );
          },
        },
      });
    },
  });
};
