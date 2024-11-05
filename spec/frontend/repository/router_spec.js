import Vue from 'vue';
import VueRouter from 'vue-router';
import { mount } from '@vue/test-utils';
import waitForPromises from 'helpers/wait_for_promises';
import { ignoreConsoleMessages } from 'helpers/console_watcher';
import BlobPage from '~/repository/pages/blob.vue';
import IndexPage from '~/repository/pages/index.vue';
import TreePage from '~/repository/pages/tree.vue';
import createRouter from '~/repository/router';

Vue.use(VueRouter);

jest.mock('~/repository/pages/blob.vue', () => ({
  template: '<div></div>',
}));
jest.mock('~/repository/pages/index.vue', () => ({
  template: '<div></div>',
}));
jest.mock('~/repository/pages/tree.vue', () => ({
  template: '<div></div>',
}));

describe('Repository router spec', () => {
  ignoreConsoleMessages([/\[Vue Router warn\]:/]);

  it.each`
    path                         | branch          | component    | componentName
    ${'/'}                       | ${'main'}       | ${IndexPage} | ${'IndexPage'}
    ${'/tree/main'}              | ${'main'}       | ${TreePage}  | ${'TreePage'}
    ${'/tree/feat(test)'}        | ${'feat(test)'} | ${TreePage}  | ${'TreePage'}
    ${'/-/tree/main'}            | ${'main'}       | ${TreePage}  | ${'TreePage'}
    ${'/-/tree/main/app/assets'} | ${'main'}       | ${TreePage}  | ${'TreePage'}
    ${'/-/tree/123/app/assets'}  | ${'main'}       | ${null}      | ${'null'}
    ${'/-/blob/main/file.md'}    | ${'main'}       | ${BlobPage}  | ${'BlobPage'}
  `('sets component as $componentName for path "$path"', async ({ path, component, branch }) => {
    const router = createRouter('', branch);
    const wrapper = mount(
      {
        template: '<router-view></router-view>',
      },
      {
        router,
        stubs: {
          TreePage,
          BlobPage,
          IndexPage,
        },
      },
    );

    await router.push(path);

    if (component) {
      expect(wrapper.findComponent(component).exists()).toBe(true);
    } else {
      expect(wrapper.html()).toBe('');
    }
  });

  describe('Storing Web IDE path globally', () => {
    const proj = 'foo-bar-group/foo-bar-proj';
    let originalGl;

    beforeEach(() => {
      originalGl = window.gl;
    });

    afterEach(() => {
      window.gl = originalGl;
    });

    it.each`
      path                         | branch          | expectedPath
      ${'/'}                       | ${'main'}       | ${`/-/ide/project/${proj}/edit/main/-/`}
      ${'/tree/main'}              | ${'main'}       | ${`/-/ide/project/${proj}/edit/main/-/`}
      ${'/tree/feat(test)'}        | ${'feat(test)'} | ${`/-/ide/project/${proj}/edit/feat(test)/-/`}
      ${'/-/tree/main'}            | ${'main'}       | ${`/-/ide/project/${proj}/edit/main/-/`}
      ${'/-/tree/main/app/assets'} | ${'main'}       | ${`/-/ide/project/${proj}/edit/main/-/app/assets/`}
      ${'/-/blob/main/file.md'}    | ${'main'}       | ${`/-/ide/project/${proj}/edit/main/-/file.md`}
    `(
      'generates the correct Web IDE url for $path',
      async ({ path, branch, expectedPath } = {}) => {
        const router = createRouter(proj, branch);

        router.push(path);

        await waitForPromises();

        expect(window.gl.webIDEPath).toBe(expectedPath);
      },
    );
  });
});
