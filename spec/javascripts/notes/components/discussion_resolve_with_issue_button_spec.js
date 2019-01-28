import resolveWithIssueButton from '~/notes/components/discussion_resolve_with_issue_button.vue';
import { shallowMount, createLocalVue } from '@vue/test-utils';
import { TEST_HOST } from 'spec/test_constants';

const localVue = createLocalVue();

describe('resolveWithIssueButton', () => {
  let wrapper;
  const link = `${TEST_HOST}/hello-world/`;

  beforeEach(() => {
    wrapper = shallowMount(resolveWithIssueButton, {
      localVue,
      sync: false,
      propsData: {
        link,
      },
    });
  });

  afterEach(() => {
    wrapper.destroy();
  });

  it('it should have a link with the provided link property as href', done => {
    localVue.nextTick(() => {
      const linkEle = wrapper.find({ ref: 'link' });

      expect(linkEle.attributes('href')).toBe(link);
      done();
    });
  });
});
