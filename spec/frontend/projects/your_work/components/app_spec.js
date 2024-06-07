import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import YourWorkProjectsApp from '~/projects/your_work/components/app.vue';

jest.mock('~/alert');

describe('YourWorkProjectsApp', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(YourWorkProjectsApp);
  };

  const findPageTitle = () => wrapper.find('h1');

  describe('template', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders Vue app with Projects h1 tag', () => {
      expect(findPageTitle().text()).toBe('Projects');
    });
  });
});
