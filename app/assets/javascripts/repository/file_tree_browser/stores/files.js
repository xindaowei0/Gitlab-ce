import { defineStore } from 'pinia';
import { createAlert } from '~/alert';
import paginatedTreeQuery from 'shared_queries/repository/paginated_tree.query.graphql';
import { TREE_PAGE_SIZE } from '~/repository/constants';
import { getRefType } from '~/repository/utils/ref_type';
import { __ } from '~/locale';

export const useFiles = defineStore('files', {
  state: () => ({
    ref: '',
    refType: '',
    projectPath: '',
    currentPath: '/',
    apolloClient: null,
    directoriesCache: {},
    expandedPathsMap: {},
    loadingPathsMap: {},
  }),

  actions: {
    initializeStore({ ref, projectPath, apolloClient, refType }) {
      this.ref = ref;
      this.projectPath = projectPath;
      this.apolloClient = apolloClient;
      this.refType = getRefType(refType);
      this.currentPath = '/';

      this.fetchDirectory('/'); // Fetch root directory contents
    },

    async fetchDirectory(dirPath) {
      const path = this.normalizePath(dirPath);
      const apiPath = path === '/' ? path : path.substring(1);

      if (this.directoriesCache[path] || this.loadingPathsMap[path]) return;

      this.loadingPathsMap = { ...this.loadingPathsMap, [path]: true };

      try {
        const { projectPath, ref, refType } = this;
        const { data } = await this.apolloClient.query({
          query: paginatedTreeQuery,
          variables: { projectPath, ref, refType, path: apiPath, pageSize: TREE_PAGE_SIZE },
        });

        const { project } = data;
        const treeData = project?.repository?.paginatedTree?.nodes[0];

        if (!treeData) throw new Error();

        const directoryContents = {
          trees: treeData.trees.nodes,
          blobs: treeData.blobs.nodes,
          submodules: treeData.submodules.nodes,
        };

        this.directoriesCache = { ...this.directoriesCache, [path]: directoryContents };
      } catch (error) {
        createAlert({ message: __('Error fetching data. Please try again.'), captureError: true });
      } finally {
        const newMap = { ...this.loadingPathsMap };
        delete newMap[path];
        this.loadingPathsMap = newMap;
      }
    },

    // Navigate to a specific directory or file
    navigateTo(path) {
      const normalizedPath = this.normalizePath(path);
      this.currentPath = normalizedPath;

      this.fetchDirectory(normalizedPath); // If it's a directory, ensure its contents are loaded
      this.expandPathAncestors(normalizedPath); // Expand parent directories in the tree
    },

    // Expand all parent directories leading to a path
    expandPathAncestors(path) {
      const normalizedPath = this.normalizePath(path);
      if (normalizedPath === '/') return;

      const segments = normalizedPath.split('/').filter(Boolean);
      let currentPath = '';

      // For each segment of the path, expand the parent directory
      segments.forEach((segment) => {
        currentPath += `/${segment}`;
        this.expandedPathsMap = { ...this.expandedPathsMap, [currentPath]: true };
        this.fetchDirectory(currentPath);
      });
    },

    normalizePath(dirPath) {
      let path = dirPath;
      if (!path.startsWith('/')) path = `/${path}`;
      if (path !== '/' && path.endsWith('/')) path = path.slice(0, -1);
      return path;
    },

    isDirectoryLoading(path) {
      return Boolean(this.loadingPathsMap[this.normalizePath(path)]);
    },

    getDirectoryContents(path) {
      return this.directoriesCache[this.normalizePath(path)] || { trees: [], blobs: [], submodules: [] };
    },
  },
});
