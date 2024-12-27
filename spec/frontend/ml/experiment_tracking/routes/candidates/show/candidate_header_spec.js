import { GlBadge, GlIcon } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CandidateHeader from '~/ml/experiment_tracking/routes/candidates/show/candidate_header.vue';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import DeleteButton from '~/ml/experiment_tracking/components/delete_button.vue';
import PageHeading from '~/vue_shared/components/page_heading.vue';

describe('ml/experiment_tracking/routes/candidates/show/candidate_header.vue', () => {
  let wrapper;

  const defaultProps = {
    info: {
      iid: '123',
      status: 'running',
      createdAt: '2024-01-01T00:00:00Z',
      authorName: 'Test User',
      authorWebUrl: '/test-user',
      experimentName: 'Test Experiment',
      pathToExperiment: '/experiment/1',
      path: '/candidate/123',
    },
  };

  const findPageHeading = () => wrapper.findComponent(PageHeading);
  const findDeleteButton = () => wrapper.findComponent(DeleteButton);
  const findTimeAgo = () => wrapper.findComponent(TimeAgoTooltip);
  const findBadge = () => wrapper.findComponent(GlBadge);
  const findAuthorLink = () => wrapper.findByTestId('author-link');
  const findExperimentLink = () => wrapper.findByTestId('experiment-link');
  const findStatusIcon = () => wrapper.findComponent(GlIcon);

  const mountComponent = (props = {}) => {
    wrapper = shallowMountExtended(CandidateHeader, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  describe('basic rendering', () => {
    beforeEach(() => {
      mountComponent();
    });

    it('renders the page heading with correct title', () => {
      expect(findPageHeading().text()).toContain('Candidate 123');
    });

    it('renders the experiment name with link', () => {
      expect(findExperimentLink().text()).toBe('Test Experiment /');
      expect(findExperimentLink().attributes('href')).toBe('/experiment/1');
    });

    it('renders the time ago component with correct timestamp', () => {
      expect(findTimeAgo().props('time')).toBe('2024-01-01T00:00:00Z');
    });

    it('renders the status badge with correct variant', () => {
      expect(findBadge().props('variant')).toBe('success');
      expect(findBadge().text()).toContain('running');
    });

    it('renders the status icon', () => {
      expect(findStatusIcon().exists()).toBe(true);
      expect(findStatusIcon().props('name')).toBe('issue-type-test-case');
    });

    it('renders the author information', () => {
      const authorLink = findAuthorLink();
      expect(authorLink.attributes('href')).toBe('/test-user');
      expect(authorLink.text()).toContain('by Test User');
    });

    it('renders the delete button component', () => {
      const deleteButton = findDeleteButton();
      expect(deleteButton.exists()).toBe(true);
      expect(deleteButton.props('deletePath')).toBe('/candidate/123');
    });
  });

  describe('status variants', () => {
    const testCases = [
      { status: 'running', variant: 'success' },
      { status: 'scheduled', variant: 'info' },
      { status: 'finished', variant: 'muted' },
      { status: 'failed', variant: 'warning' },
      { status: 'killed', variant: 'danger' },
    ];

    testCases.forEach(({ status, variant }) => {
      it(`renders correct badge variant for ${status} status`, () => {
        mountComponent({
          info: {
            ...defaultProps.info,
            status,
          },
        });

        expect(findBadge().props('variant')).toBe(variant);
      });
    });
  });

  describe('when author is not provided', () => {
    beforeEach(() => {
      mountComponent({
        info: {
          ...defaultProps.info,
          authorName: null,
          authorWebUrl: null,
        },
      });
    });

    it('does not render author link', () => {
      const authorLinks = wrapper.findAll('.js-user-link');
      expect(authorLinks.length).toBe(0);
    });
  });

  describe('delete button configuration', () => {
    beforeEach(() => {
      mountComponent();
    });

    it('passes correct props to delete button', () => {
      const deleteButton = findDeleteButton();
      expect(deleteButton.props()).toMatchObject({
        deletePath: '/candidate/123',
        deleteConfirmationText:
          'Deleting this candidate will delete the associated parameters, metrics, and metadata.',
        actionPrimaryText: 'Delete candidate',
        modalTitle: 'Delete candidate?',
      });
    });
  });
});
