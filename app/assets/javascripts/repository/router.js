import { escapeRegExp } from 'lodash';
import Vue from 'vue';
import VueRouter from 'vue-router';
import { joinPaths, webIDEUrl } from '~/lib/utils/url_utility';
import BlobPage from './pages/blob.vue';
import IndexPage from './pages/index.vue';
import TreePage from './pages/tree.vue';
import { getRefType } from './utils/ref_type';

Vue.use(VueRouter);

/*
 * VUE 3 compatibility fix. In Vue 3, when a route parameter contains
 * a path, for example, /foo/bar/123, the path will be converted to an
 * array where each element is a segment of the path: [foo, bar, 123]
 */
const stringifyPath = (path) => (Array.isArray(path) ? path.join('/') : path);

export default function createRouter(base, baseRef) {
  const treePathRoute = {
    component: TreePage,
    props: (route) => ({
      path: stringifyPath(route.params.path)?.replace(/^\//, '') || '/',
      refType: getRefType(route.query.ref_type || null),
    }),
  };

  const blobPathRoute = {
    component: BlobPage,
    props: (route) => {
      return {
        path: stringifyPath(route.params.path),
        projectPath: base,
        refType: getRefType(route.query.ref_type || null),
      };
    },
  };

  const baseRouteConfigurations = [
    {
      name: 'treePathDecoded',
      // Sometimes the ref needs decoding depending on how the backend sends it to us
      path: `/tree/${decodeURI(baseRef)}/:path*`,
      ...treePathRoute,
    },
    {
      name: 'treePath',
      // Support without decoding as well just in case the ref doesn't need to be decoded
      path: `/tree/${escapeRegExp(baseRef)}/:path*`,
      ...treePathRoute,
    },
    {
      name: 'blobPathDecoded',
      // Sometimes the ref needs decoding depending on how the backend sends it to us
      path: `/blob/${decodeURI(baseRef)}/:path*`,
      ...blobPathRoute,
    },
    {
      name: 'blobPath',
      // Support without decoding as well just in case the ref doesn't need to be decoded
      path: `/blob/${escapeRegExp(baseRef)}/:path*`,
      ...blobPathRoute,
    },
  ];
  const prefixedBaseRouteConfigurations = baseRouteConfigurations.map((config) => {
    return {
      ...config,
      name: `${config.name}prefixed`,
      path: `/-${config.path}`,
    };
  });

  const router = new VueRouter({
    mode: 'history',
    base: joinPaths(gon.relative_url_root || '', base),
    routes: [
      ...baseRouteConfigurations,
      ...prefixedBaseRouteConfigurations,
      {
        path: '/',
        name: 'projectRoot',
        component: IndexPage,
        props: {
          refType: 'HEADS',
        },
        meta: {
          refType: 'HEADS',
        },
      },
    ],
  });

  router.afterEach((to) => {
    if (!to.matched?.length) {
      return;
    }

    const needsClosingSlash = !to.name.includes('blobPath');
    const path = Array.isArray(to.params.path) ? to.params.path.join('/') : to.params.path;

    window.gl.webIDEPath = webIDEUrl(
      joinPaths('/', base, 'edit', decodeURI(baseRef), '-', path || '', needsClosingSlash && '/'),
    );
  });

  return router;
}
