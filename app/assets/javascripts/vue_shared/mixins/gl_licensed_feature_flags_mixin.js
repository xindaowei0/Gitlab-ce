export default () => ({
  inject: {
    glFeatures: {
      from: 'glLicensedFeatures',
      default: () => ({}),
    },
  },
});
