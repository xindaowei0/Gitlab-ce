import { GlIcon, GlCard, GlSprintf, GlProgressBar } from '@gitlab/ui';
import { GlSingleStat } from '@gitlab/ui/src/charts';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import RepositoryHealthDetailsStorageBreakdown from '~/usage_quotas/storage/project/components/repository_health_details/repository_health_details_storage_breakdown.vue';
import { MOCK_REPOSITORY_HEALTH_DETAILS } from 'jest/usage_quotas/storage/mock_data';

jest.mock('~/lib/utils/number_utils', () => ({
  numberToHumanSize: jest.fn((size) => `${size} MiB`),
}));

describe('RepositoryHealthDetailsStorageBreakdown', () => {
  let wrapper;

  const defaultProps = {
    healthDetails: MOCK_REPOSITORY_HEALTH_DETAILS,
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(RepositoryHealthDetailsStorageBreakdown, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      stubs: {
        GlSprintf,
      },
    });
  };

  const findTitle = () => wrapper.findByTestId('repository-health-storage-title');
  const findDiskIcon = () => wrapper.findComponent(GlIcon);
  const findGlCards = () => wrapper.findAllComponents(GlCard);
  const findGlSingleStats = () => wrapper.findAllComponents(GlSingleStat);
  const findProgressBars = () => wrapper.findAllComponents(GlProgressBar);

  const findObjectsStorageCard = () =>
    wrapper.findByTestId('repository-health-storage-object-storage-card');
  const findObjectsStorageCardStats = () => findObjectsStorageCard().findComponent(GlSingleStat);
  const findReferencesCard = () =>
    wrapper.findByTestId('repository-health-storage-references-card');
  const findReferencesCardStats = () => findReferencesCard().findComponent(GlSingleStat);

  const findRecentObjects = () => wrapper.findByTestId('repository-health-storage-recent-objects');
  const findRecentObjectsPercentage = () =>
    wrapper.findByTestId('repository-health-storage-recent-objects-percentage');
  const findRecentObjectsProgressBar = () => findRecentObjects().findComponent(GlProgressBar);

  const findStaleObjects = () => wrapper.findByTestId('repository-health-storage-stale-objects');
  const findStaleObjectsPercentage = () =>
    wrapper.findByTestId('repository-health-storage-stale-objects-percentage');
  const findStaleObjectsProgressBar = () => findStaleObjects().findComponent(GlProgressBar);

  describe('template', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders the storage breakdown title with disk icon', () => {
      expect(findTitle().text()).toContain('Storage breakdown');
      expect(findDiskIcon().props('name')).toBe('disk');
    });

    it('renders three cards', () => {
      expect(findGlCards()).toHaveLength(3);
    });

    it('renders two single stat components for objects and references', () => {
      expect(findGlSingleStats()).toHaveLength(2);
    });

    it('renders two progress bars for recent and stale objects', () => {
      expect(findProgressBars()).toHaveLength(2);
    });
  });

  describe('objects storage card', () => {
    beforeEach(() => {
      createComponent();
    });

    it('displays objects storage size stats', () => {
      expect(findObjectsStorageCardStats().props('title')).toBe('Objects storage');
      expect(findObjectsStorageCardStats().props('value')).toBe(
        `${MOCK_REPOSITORY_HEALTH_DETAILS.objects.size} MiB`,
      );
    });

    it('displays object storage size as a percentage of total', () => {
      const expectedPercent = (
        (MOCK_REPOSITORY_HEALTH_DETAILS.objects.size / MOCK_REPOSITORY_HEALTH_DETAILS.size) *
        100
      ).toFixed(2);

      expect(findObjectsStorageCard().text().replace(/\s+/g, ' ')).toContain(
        `${expectedPercent} % of total`,
      );
    });
  });

  describe('references card', () => {
    beforeEach(() => {
      createComponent();
    });

    it('displays objects storage size stats', () => {
      expect(findReferencesCardStats().props('title')).toBe('References');
      expect(findReferencesCardStats().props('value')).toBe(
        `${MOCK_REPOSITORY_HEALTH_DETAILS.references.packedSize} MiB`,
      );
    });

    it('displays total loose refs', () => {
      expect(findReferencesCard().text().replace(/\s+/g, ' ')).toContain(
        `${MOCK_REPOSITORY_HEALTH_DETAILS.references.looseCount} loose refs`,
      );
    });
  });

  describe('recent objects progress bar', () => {
    const expectedPercent = (
      (MOCK_REPOSITORY_HEALTH_DETAILS.objects.recentSize /
        MOCK_REPOSITORY_HEALTH_DETAILS.objects.size) *
      100
    ).toFixed(2);

    beforeEach(() => {
      createComponent();
    });

    it('displays correct progress bar title', () => {
      expect(findRecentObjects().find('label').text()).toBe('Recent objects');
    });

    it('displays correct progress bar percentage text', () => {
      expect(findRecentObjectsPercentage().classes('gl-text-green-600')).toBe(true);
      expect(findRecentObjectsPercentage().text()).toBe(
        `${MOCK_REPOSITORY_HEALTH_DETAILS.objects.recentSize} MiB (${expectedPercent}%)`,
      );
    });

    it('displays the progress bar correctly', () => {
      expect(findRecentObjectsProgressBar().props('variant')).toBe('success');
      expect(findRecentObjectsProgressBar().props('value')).toBe(expectedPercent);
    });
  });

  describe('stale objects progress bar', () => {
    const expectedPercent = (
      (MOCK_REPOSITORY_HEALTH_DETAILS.objects.staleSize /
        MOCK_REPOSITORY_HEALTH_DETAILS.objects.size) *
      100
    ).toFixed(2);

    beforeEach(() => {
      createComponent();
    });

    it('displays correct progress bar title', () => {
      expect(findStaleObjects().find('label').text()).toBe('Stale objects');
    });

    it('displays correct progress bar percentage text', () => {
      expect(findStaleObjectsPercentage().classes('gl-text-green-600')).not.toBe(true);
      expect(findStaleObjectsPercentage().text()).toBe(
        `${MOCK_REPOSITORY_HEALTH_DETAILS.objects.staleSize} MiB (${expectedPercent}%)`,
      );
    });

    it('displays the progress bar correctly', () => {
      expect(findStaleObjectsProgressBar().props('variant')).toBe('warning');
      expect(findStaleObjectsProgressBar().props('value')).toBe(expectedPercent);
    });
  });
});
