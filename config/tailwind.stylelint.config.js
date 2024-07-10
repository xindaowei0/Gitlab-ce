module.exports = {
  rules: {
    'selector-class-pattern': [
      '^gl-',
      {
        message: 'Do not reference Utility classes in stylesheets, use distinct class names',
        severity: 'error',
      },
    ],
  },
};
