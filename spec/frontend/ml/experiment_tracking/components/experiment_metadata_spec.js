import { mount } from '@vue/test-utils';
import { GlTableLite } from '@gitlab/ui';
import ExperimentMetadata from '~/ml/experiment_tracking/components/experiment_metadata.vue';
import { MOCK_EXPERIMENT, MOCK_EXPERIMENT_METADATA } from '../routes/experiments/show/mock_data';

describe('MlExperimentsShow', () => {
  let wrapper;

  const createWrapper = (experiment = MOCK_EXPERIMENT) => {
    wrapper = mount(ExperimentMetadata, {
      propsData: { experiment },
    });
  };

  const createWrapperWithExperimentMetadata = () => {
    createWrapper({ ...MOCK_EXPERIMENT, metadata: MOCK_EXPERIMENT_METADATA });
  };

  const findMetadataTableRow = (idx) =>
    wrapper.findComponent(GlTableLite).findAll('.experiment-metadata tbody > tr').at(idx);
  const findMetadataTableColumn = (row, col) => findMetadataTableRow(row).findAll('td').at(col);
  const findMetadataHeader = () => wrapper.find('.experiment-metadata h3');
  const findMetadataEmptyState = () => wrapper.find('.experiment-metadata .gl-text-subtle');

  describe('Experiments metadata', () => {
    it('has correct header', () => {
      createWrapper();

      expect(findMetadataHeader().text()).toBe('Experiment metadata');
    });

    it('shows empty state if there is no metadata', () => {
      createWrapper();

      expect(findMetadataEmptyState().text()).toBe('No logged experiment metadata');
    });

    it('shows the metadata', () => {
      createWrapperWithExperimentMetadata();

      MOCK_EXPERIMENT_METADATA.forEach((metadata, idx) => {
        expect(findMetadataTableColumn(idx, 0).text()).toContain(metadata.name);
        expect(findMetadataTableColumn(idx, 1).text()).toContain(metadata.value);
      });
    });
  });
});
