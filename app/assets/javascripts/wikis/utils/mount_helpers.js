import Vue from 'vue';
import WikiSidebarHeader from '../components/wiki_sidebar_header.vue';

export const mountSidebarHeader = () => {
  const el = document.querySelector('.js-wiki-sidebar-header');

  if (!el) return false;

  return new Vue({
    el,
    render: (createElement) => createElement(WikiSidebarHeader),
  });
};
