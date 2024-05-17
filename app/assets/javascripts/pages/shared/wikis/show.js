import Vue from 'vue';
import Wikis from './wikis';
import WikiContent from './components/wiki_content.vue';
import WikiMoreDropdown from './components/wiki_more_dropdown.vue';

const mountWikiContentApp = () => {
  const el = document.querySelector('.js-async-wiki-page-content');

  if (el) {
    const { getWikiContentUrl } = el.dataset;

    // eslint-disable-next-line no-new
    new Vue({
      el,
      render(createElement) {
        return createElement(WikiContent, {
          props: { getWikiContentUrl },
        });
      },
    });
  }
};

const mountWikiMoreDropdownApp = () => {
  const el = document.querySelector('#js-more-actions');

  if (!el) return false;
  const {
    newUrl,
    history,
    print,
    templatesUrl,
    templatesLinkClass,
    cloneUrl,
    cloneLinkClass,
  } = el.dataset;

  return new Vue({
    el,
    provide: {
      newUrl,
      history,
      print: JSON.parse(print),
      templatesUrl,
      templatesLinkClass,
      cloneUrl,
      cloneLinkClass,
    },
    render(createElement) {
      return createElement(WikiMoreDropdown);
    },
  });
};

export const mountApplications = () => {
  // eslint-disable-next-line no-new
  new Wikis();
  mountWikiContentApp();
  mountWikiMoreDropdownApp();
};
