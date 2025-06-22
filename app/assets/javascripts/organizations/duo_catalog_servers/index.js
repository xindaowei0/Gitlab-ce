import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { parseBoolean } from '~/lib/utils/common_utils';
import DuoCatalogServersApp from './components/app.vue';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export default () => {
  const el = document.getElementById('js-duo-catalog-servers');
  
  if (!el) return false;
  
  const { 
    organizationPath,
    servers,
    canCreateServer,
    searchQuery,
    sortBy,
    filterBy,
  } = el.dataset;
  
  return new Vue({
    el,
    apolloProvider,
    methods: {
      onSearch({ search, sort, filter }) {
        const params = new URLSearchParams(window.location.search);
        
        if (search) {
          params.set('search', search);
        } else {
          params.delete('search');
        }
        
        if (sort) {
          params.set('sort', sort);
        } else {
          params.delete('sort');
        }
        
        if (filter) {
          params.set('filter', filter);
        } else {
          params.delete('filter');
        }
        
        const queryString = params.toString();
        const url = `${window.location.pathname}${queryString ? `?${queryString}` : ''}`;
        
        window.location.href = url;
      },
      onPageChange(page) {
        const params = new URLSearchParams(window.location.search);
        params.set('page', page);
        
        const queryString = params.toString();
        const url = `${window.location.pathname}?${queryString}`;
        
        window.location.href = url;
      },
    },
    render(createElement) {
      return createElement(DuoCatalogServersApp, {
        props: {
          organizationPath,
          servers: JSON.parse(servers || '[]'),
          canCreateServer: parseBoolean(canCreateServer),
          initialSearchQuery: searchQuery || '',
          initialSortBy: sortBy || 'name_asc',
          initialFilterBy: filterBy || 'all',
        },
        on: {
          search: this.onSearch,
          'page-change': this.onPageChange,
        },
      });
    },
  });
};