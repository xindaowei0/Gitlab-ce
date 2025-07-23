import { nextTick } from 'vue';
import { GlLoadingIcon } from '@gitlab/ui';
import MockAdapter from 'axios-mock-adapter';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import axios from '~/lib/utils/axios_utils';
import waitForPromises from 'helpers/wait_for_promises';
import CollationChecker from '~/admin/database_diagnostics/components/collation_checker.vue';

describe('CollationChecker component', () => {
  let wrapper;
  let mockAxios;

  const findTitle = () => wrapper.findByTestId('title');
  const findRunButton = () => wrapper.findByTestId('run-diagnostics-button');
  const findLoadingAlert = () => wrapper.findByTestId('loading-alert');
  const findRunningAlert = () => wrapper.findByTestId('running-alert');
  const findErrorAlert = () => wrapper.findByTestId('error-alert');
  const findNoResultsMessage = () => wrapper.findByTestId('no-results-message');

  // Database sections
  const findDatabaseMain = () => wrapper.findByTestId('database-main');
  const findDatabaseCI = () => wrapper.findByTestId('database-ci');

  // Other sections
  const findCollationInfoAlert = () => wrapper.findByTestId('collation-info-alert');
  const findCorruptedIndexesTable = () => wrapper.findByTestId('corrupted-indexes-table');
  const findNoCollationMismatchesAlert = () =>
    wrapper.findByTestId('no-collation-mismatches-alert');
  const findNoCorruptedIndexesAlert = () => wrapper.findByTestId('no-corrupted-indexes-alert');

  // Action card
  const findActionCard = () => wrapper.findByTestId('action-card');
  const findLearnMoreButton = () => wrapper.findByTestId('learn-more-button');
  const findContactSupportButton = () => wrapper.findByTestId('contact-support-button');

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(CollationChecker, {
      propsData: {
        runCollationCheckUrl: '/admin/database_diagnostics/run_collation_check.json',
        collationCheckResultsUrl: '/admin/database_diagnostics/collation_check_results.json',
        ...props,
      },
    });
  };

  const mockResults = {
    metadata: {
      last_run_at: '2025-07-23T10:00:00Z',
    },
    databases: {
      main: {
        collation_mismatches: [
          {
            collation_name: 'en_US.UTF-8',
            provider: 'c',
            stored_version: '2.28',
            actual_version: '2.31',
          },
        ],
        corrupted_indexes: [
          {
            index_name: 'index_users_on_name',
            table_name: 'users',
            affected_columns: 'name',
            index_type: 'btree',
            is_unique: true,
            size_bytes: 5678901,
            corruption_types: ['duplicates'],
            needs_deduplication: true,
          },
        ],
      },
      ci: {
        collation_mismatches: [],
        corrupted_indexes: [],
      },
    },
  };

  const noIssuesResults = {
    metadata: {
      last_run_at: '2025-07-23T10:00:00Z',
    },
    databases: {
      main: {
        collation_mismatches: [],
        corrupted_indexes: [],
      },
    },
  };

  beforeEach(() => {
    mockAxios = new MockAdapter(axios);
  });

  afterEach(() => {
    mockAxios.restore();
  });

  describe('initial state', () => {
    beforeEach(() => {
      mockAxios.onGet('/admin/database_diagnostics/collation_check_results.json').reply(404, {
        error: 'No results available yet',
      });
      createComponent();
    });

    it('renders the title', () => {
      expect(findTitle().exists()).toBe(true);
    });

    it('shows a loading indicator initially', () => {
      expect(findLoadingAlert().exists()).toBe(true);
      expect(findLoadingAlert().findComponent(GlLoadingIcon).exists()).toBe(true);
    });

    it('shows no results message after loading', async () => {
      await waitForPromises();

      expect(findLoadingAlert().exists()).toBe(false);
      expect(findNoResultsMessage().exists()).toBe(true);
    });

    it('enables the run button after loading completes', async () => {
      await waitForPromises();

      expect(findRunButton().attributes('disabled')).toBeUndefined();
    });
  });

  describe('with results showing collation mismatches', () => {
    beforeEach(async () => {
      mockAxios
        .onGet('/admin/database_diagnostics/collation_check_results.json')
        .reply(200, mockResults);
      createComponent();
      await waitForPromises();
    });

    it('renders both database sections', () => {
      expect(findDatabaseMain().exists()).toBe(true);
      expect(findDatabaseCI().exists()).toBe(true);
    });

    it('displays collation mismatches alert', () => {
      expect(findCollationInfoAlert().exists()).toBe(true);
    });

    it('displays corrupted indexes table', () => {
      expect(findCorruptedIndexesTable().exists()).toBe(true);
    });

    it('displays action card with remediation links', () => {
      expect(findActionCard().exists()).toBe(true);
      expect(findLearnMoreButton().exists()).toBe(true);
      expect(findContactSupportButton().exists()).toBe(true);
    });
  });

  describe('with no issues', () => {
    beforeEach(async () => {
      mockAxios
        .onGet('/admin/database_diagnostics/collation_check_results.json')
        .reply(200, noIssuesResults);
      createComponent();
      await waitForPromises();
    });

    it('shows success alerts for no mismatches and no corrupted indexes', () => {
      expect(findNoCollationMismatchesAlert().exists()).toBe(true);
      expect(findNoCorruptedIndexesAlert().exists()).toBe(true);
    });

    it('does not display the action card', () => {
      expect(findActionCard().exists()).toBe(false);
    });
  });

  describe('running diagnostics', () => {
    beforeEach(async () => {
      // Initial load - no results
      mockAxios.onGet('/admin/database_diagnostics/collation_check_results.json').reply(404);
      createComponent();
      await waitForPromises();

      // Reset mock history
      mockAxios.reset();

      // Set up for the run request
      mockAxios.onPost('/admin/database_diagnostics/run_collation_check.json').reply(200);
    });

    it('shows loading state when run button is clicked', async () => {
      // Prevent polling by mocking the startPolling method
      jest.spyOn(wrapper.vm, 'startPolling').mockImplementation(() => {});

      findRunButton().vm.$emit('click');
      await nextTick();

      expect(findRunningAlert().exists()).toBe(true);
      expect(findRunButton().attributes('disabled')).toBe('true');
    });

    it('makes the correct API call when run button is clicked', async () => {
      // Prevent polling by mocking the startPolling method
      jest.spyOn(wrapper.vm, 'startPolling').mockImplementation(() => {});

      findRunButton().vm.$emit('click');
      await nextTick();
      await waitForPromises(); // Make sure the API call completes

      expect(mockAxios.history.post.length).toBeGreaterThan(0);
      expect(mockAxios.history.post[0].url).toBe(
        '/admin/database_diagnostics/run_collation_check.json',
      );
    });

    it('updates the view when results are available', async () => {
      // First click the button - this starts polling
      // We'll avoid real polling by mocking startPolling
      jest.spyOn(wrapper.vm, 'startPolling').mockImplementation(() => {});

      findRunButton().vm.$emit('click');
      await nextTick();

      // Verify we're in loading state
      expect(findRunningAlert().exists()).toBe(true);

      // Now change the mock to return results and manually update the component
      mockAxios
        .onGet('/admin/database_diagnostics/collation_check_results.json')
        .reply(200, mockResults);

      // Set results directly instead of polling
      wrapper.vm.results = mockResults;
      wrapper.vm.isRunning = false;
      await nextTick();

      // Verify we've updated the UI
      expect(findRunningAlert().exists()).toBe(false);
      expect(findDatabaseMain().exists()).toBe(true);
      expect(findDatabaseCI().exists()).toBe(true);
    });
  });

  describe('error handling', () => {
    it('displays error alert when API request fails', async () => {
      mockAxios.onGet('/admin/database_diagnostics/collation_check_results.json').reply(500, {
        error: 'Internal server error',
      });

      createComponent();
      await waitForPromises();

      expect(findErrorAlert().exists()).toBe(true);
      expect(findErrorAlert().text()).toContain('Internal server error');
    });

    it('displays error alert when run diagnostic request fails', async () => {
      mockAxios.onGet('/admin/database_diagnostics/collation_check_results.json').reply(404);
      createComponent();
      await waitForPromises();

      // Set up mock for the button click
      mockAxios.onPost('/admin/database_diagnostics/run_collation_check.json').reply(500, {
        error: 'Failed to schedule diagnostics',
      });

      // Prevent polling
      jest.spyOn(wrapper.vm, 'startPolling').mockImplementation(() => {});

      findRunButton().vm.$emit('click');
      await waitForPromises();

      expect(findErrorAlert().exists()).toBe(true);
      expect(findErrorAlert().text()).toContain('Failed to schedule diagnostics');
    });
  });
});
