const exclusionsListRegExp = [
  '^node_modules\/.*',
  // https://gitlab.com/gitlab-org/gitlab/issues/28717
  // https://gitlab.com/gitlab-org/gitlab/issues/33024
  '^app\/assets\/javascripts\/ide\/.*\.(?:js|vue)$',
  // https://gitlab.com/gitlab-org/gitlab/issues/37987
  '^ee\/app\/assets\/javascripts\/vue_shared\/.*\.(?:js|vue)$',

  // https://gitlab.com/gitlab-org/gitlab/issues/28716
  '^(?:ee/)?app\/assets\/javascripts\/filtered_search\/.*\.js$',

  // https://gitlab.com/gitlab-org/gitlab/issues/28719
  '^app\/assets\/javascripts\/image_diff\/.*\.js$'
];

/** @type {import('dependency-cruiser').IConfiguration} */
module.exports = {
  forbidden: [
    {
      name: 'no-circular',
      severity: 'error',
      comment: 'Circular dependencies are not allowed',
      from: {"pathNot": "^(node_modules)"},
      to: {
        circular: true
      }
    },
  ],
  options: {
    // include any modules that should be tracked but not displayed when generating reports
    doNotFollow: {
      path: 'node_modules',
    },
    exclude: {
      path: exclusionsListRegExp
    },
    // NOTE: This option is required to resolve aliases from the webpack config
    webpackConfig: {
      fileName: './config/webpack.config.js'
    },
    cache: {
      // Use Yarn's cache directory
      folder: '.yarn-cache/depcruise-cache',
      strategy: 'metadata',
      // With compression the cache is around 2MB
      // Without Compression, cache is 20 times larger
      compress: true
    },
    // Optimize module resolution
    moduleSystems: ["es6", "cjs", "amd"]
  }
};
