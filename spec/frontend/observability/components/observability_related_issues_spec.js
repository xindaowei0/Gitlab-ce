import RelatedIssuesBlock from '~/related_issues/components/related_issues_block.vue';
import ObservabilityRelatedIssues from '~/observability/components/observability_related_issues.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import { createAlert } from '~/alert';
import { mockRelatedIssues } from '../mock_data';

jest.mock('~/alert');
jest.mock('lodash/uniqueId', () => jest.fn(() => 'fake-container-class'));

describe('ObservabilityRelatedIssues', () => {
  let wrapper;

  const findRelatedIssuesBlock = () => wrapper.findComponent(RelatedIssuesBlock);

  const createWrapper = (props = {}) => {
    wrapper = shallowMountExtended(ObservabilityRelatedIssues, {
      propsData: {
        issues: [],
        fetchingIssues: false,
        error: null,
        ...props,
      },
    });
  };

  describe('default behaviour', () => {
    beforeEach(() => createWrapper());

    it('renders the related issues block', () => {
      expect(findRelatedIssuesBlock().props()).toMatchObject({
        helpPath: '#',
        isFetching: false,
        relatedIssues: [],
        canAdmin: false,
        canReorder: false,
        isFormVisible: false,
        showCategorizedIssues: false,
        issuableType: 'issue',
        pathIdSeparator: '#',
      });
    });

    it('sets the related issues block header text', () => {
      expect(findRelatedIssuesBlock().text()).toContain('Issues');
    });

    it('sets the related issues block empty message', () => {
      expect(findRelatedIssuesBlock().text()).toContain(
        "Add issues to show that they're related or that one is blocking others.",
      );
    });

    it('renders an alert container', () => {
      expect(wrapper.findByTestId('alert-container').classes()).toStrictEqual([
        'fake-container-class',
      ]);
    });

    it('does not call createAlert', () => {
      expect(createAlert).not.toHaveBeenCalled();
    });
  });

  describe('when fetchingIssues=true', () => {
    beforeEach(() => createWrapper({ fetchingIssues: true }));

    it('sets isFetching to true on the related issues block', () => {
      expect(findRelatedIssuesBlock().props()).toMatchObject({
        isFetching: true,
      });
    });
  });

  describe('when there are issues', () => {
    beforeEach(() => createWrapper({ issues: mockRelatedIssues }));

    it('sets the relatedIssues prop on the related issues block', () => {
      expect(findRelatedIssuesBlock().props()).toMatchObject({
        relatedIssues: mockRelatedIssues,
      });
    });
  });

  describe('when there is an error', () => {
    const error = new Error('Foo bar');

    beforeEach(() => createWrapper({ error }));

    it('calls createAlert', () => {
      expect(createAlert).toHaveBeenCalledWith({
        error,
        message: 'Error: Failed to load related issues. Try reloading the page.',
        parent: wrapper.vm.$el,
        captureError: true,
        containerSelector: '.fake-container-class',
      });
    });
  });
});
