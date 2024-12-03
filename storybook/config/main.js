const IS_EE = require('../../config/helpers/is_ee_env');

const config = {
  stories: [
    '../../app/assets/javascripts/**/*.stories.js',
    IS_EE && '../../ee/app/assets/javascripts/**/*.stories.js',
  ].filter(Boolean),
  addons: ['@storybook/addon-essentials', '@storybook/addon-a11y'],
  framework: { name: '@storybook/vue-webpack5' },
};

export default config;
