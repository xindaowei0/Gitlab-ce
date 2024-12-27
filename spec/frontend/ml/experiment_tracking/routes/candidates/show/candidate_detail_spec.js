import { GlAvatarLabeled, GlButton, GlTab, GlTableLite } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CandidateDetail from '~/ml/experiment_tracking/routes/candidates/show/candidate_detail.vue';
import { newCandidate } from 'jest/ml/model_registry/mock_data';

describe('ml/experiment_tracking/routes/candidates/show/candidate_detail.vue', () => {
  let wrapper;

  const defaultProps = {
    candidate: newCandidate(),
  };

  const findAllTabs = () => wrapper.findAllComponents(GlTab);
  const findMlflowIdButton = () => wrapper.findComponent(GlButton);
  const findMetricsTable = () => wrapper.findComponent(GlTableLite);
  const findMetadata = () => wrapper.findByTestId('metadata');
  const findMlflowRunId = () => wrapper.findByTestId('mlflow-run-id');
  const findCiJobPathLink = () => wrapper.findByTestId('ci-job-path');
  const findArtifactLink = () => wrapper.findByTestId('artifacts-link');
  const findAvatarLabeled = () => wrapper.findComponent(GlAvatarLabeled);
  const findParametersSection = () => wrapper.findByTestId('parameters');
  const findCiSection = () => wrapper.findByTestId('ci');
  const findArtifactsTab = () => wrapper.findByTestId('artifacts');
  const findMetricsTab = () => wrapper.findByTestId('metrics');

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(CandidateDetail, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  describe('Basic rendering', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders all three tabs', () => {
      const tabs = findAllTabs();
      expect(tabs).toHaveLength(3);
      expect(tabs.at(0).attributes('title')).toBe('Details & Metadata');
      expect(tabs.at(1).attributes('title')).toBe('Artifacts');
      expect(tabs.at(2).attributes('title')).toBe('Performance');
    });

    it('displays MLflow run ID', () => {
      expect(findMlflowRunId().text()).toBe('abcdefg');
    });

    it('renders metadata section', () => {
      expect(findMetadata().text()).toContain('FileName');
      expect(findMetadata().text()).toContain('test.py');
    });
  });

  describe('Parameters section', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders parameters table when parameters exist', () => {
      expect(findParametersSection().text()).toContain('Algorithm');
      expect(findParametersSection().text()).toContain('Decision Tree');
    });

    it('shows no parameters message when parameters are empty', () => {
      createComponent({
        candidate: {
          ...defaultProps.candidate,
          params: [],
        },
      });
      expect(findParametersSection().text()).toContain('No logged parameters');
    });
  });

  describe('CI information section', () => {
    it('renders CI job information when available', () => {
      createComponent();
      expect(findCiJobPathLink().text()).toContain('test');
    });

    it('renders user information when available', () => {
      createComponent();
      expect(findAvatarLabeled().text()).toContain('CI User');
    });

    it('shows no CI message when CI information is missing', () => {
      createComponent({
        candidate: {
          ...defaultProps.candidate,
          info: { ...defaultProps.candidate.info, ciJob: null },
        },
      });
      expect(findCiSection().text()).toContain('Candidate not linked to a CI build');
    });
  });

  describe('Metrics table', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders metrics table with correct columns', () => {
      const fields = findMetricsTable().props('fields');
      expect(fields).toHaveLength(5);
      expect(fields.map((e) => e.label)).toEqual([
        'Metric',
        'Step 0',
        'Step 1',
        'Step 2',
        'Step 3',
      ]);
    });

    it('formats metrics data correctly', () => {
      expect(findMetricsTable().vm.$attrs.items).toContainEqual({
        name: 'Accuracy',
        1: '.99',
        2: '.98',
        3: '.97',
      });
    });

    it('shows no metrics message when metrics are empty', () => {
      createComponent({
        candidate: {
          ...defaultProps.candidate,
          metrics: [],
        },
      });
      expect(findMetricsTab().text()).toContain('No logged metrics');
    });
  });

  describe('MLflow ID copy button', () => {
    beforeEach(() => {
      createComponent();
    });

    it('copies MLflow ID to clipboard when clicked', async () => {
      jest.spyOn(navigator.clipboard, 'writeText').mockImplementation(() => Promise.resolve());
      await findMlflowIdButton().vm.$emit('click');
      expect(navigator.clipboard.writeText).toHaveBeenCalledWith('abcdefg');
    });
  });

  describe('Artifacts tab', () => {
    it('renders artifact link when available', () => {
      createComponent();
      expect(findArtifactLink().attributes('href')).toBe('path_to_artifact');
    });

    it('shows no artifacts message when artifact path is missing', () => {
      createComponent({
        candidate: {
          ...defaultProps.candidate,
          info: { ...defaultProps.candidate.info, pathToArtifact: null },
        },
      });
      expect(findArtifactsTab().text()).toContain('No logged artifacts');
    });
  });
});
