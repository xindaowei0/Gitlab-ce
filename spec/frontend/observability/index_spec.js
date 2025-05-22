import { createWrapper } from '@vue/test-utils';
import { nextTick } from 'vue';
import initObservability from '~/observability/index';
import ObservabilityApp from '~/observability/components/app.vue';
import { getSystemColorScheme } from '~/lib/utils/css_utils';

jest.mock('~/lib/utils/css_utils', () => ({
  getSystemColorScheme: jest.fn(),
}));

jest.mock('~/observability/components/app.vue', () => ({
  name: 'ObservabilityApp',
  props: {
    o11yUrl: String,
    path: String,
    authTokens: Object,
    title: String,
    colorMode: String,
  },
  data() {
    return {};
  },
  render(h) {
    return h('div', { class: 'observability-app' });
  },
}));

describe('Observability Index', () => {
  let appRoot;
  let wrapper;

  const createAppRoot = (colorMode = null) => {
    appRoot = document.createElement('div');
    appRoot.setAttribute('id', 'js-observability');
    appRoot.dataset.o11yUrl = 'https://o11y.example.com';
    appRoot.dataset.path = 'traces-explorer';
    if (colorMode) {
      appRoot.dataset.colorMode = colorMode;
    }
    document.body.appendChild(appRoot);

    const app = initObservability();
    wrapper = createWrapper(app);
    return app;
  };

  afterEach(() => {
    if (appRoot) {
      appRoot.remove();
      appRoot = null;
    }
    if (wrapper) {
      wrapper.destroy();
      wrapper = null;
    }
  });

  const findObservabilityApp = () => wrapper.findComponent(ObservabilityApp);

  describe('when there is no app root', () => {
    it('returns null', () => {
      expect(initObservability()).toBeNull();
    });
  });

  describe('when there is an app root', () => {
    beforeEach(() => {
      createAppRoot();
    });

    it('renders the app', () => {
      expect(findObservabilityApp().exists()).toBe(true);
    });

    describe('color mode', () => {
      const testCases = [
        {
          name: 'uses light mode when explicitly set to light',
          colorMode: '1',
          expectedMode: 'light',
        },
        {
          name: 'uses dark mode when explicitly set to dark',
          colorMode: '2',
          expectedMode: 'dark',
        },
        {
          name: 'maps system mode to light when system is in light mode',
          colorMode: '3',
          systemMode: 'gl-light',
          expectedMode: 'light',
        },
        {
          name: 'maps system mode to dark when system is in dark mode',
          colorMode: '3',
          systemMode: 'gl-dark',
          expectedMode: 'dark',
        },
        {
          name: 'defaults to light mode when colorMode is invalid',
          colorMode: 'invalid',
          expectedMode: 'light',
        },
      ];

      testCases.forEach(({ name, colorMode, systemMode, expectedMode }) => {
        // eslint-disable-next-line jest/valid-title
        it(name, async () => {
          if (systemMode) {
            getSystemColorScheme.mockReturnValue(systemMode);
          }
          createAppRoot(colorMode);
          await nextTick();

          const observabilityApp = findObservabilityApp();
          expect(observabilityApp.exists()).toBe(true);
          expect(observabilityApp.props('colorMode')).toBe(expectedMode);
        });
      });
    });
  });
});
