import * as types from '~/create_cluster/eks_cluster/store/mutation_types';
import createState from '~/create_cluster/eks_cluster/store/state';
import mutations from '~/create_cluster/eks_cluster/store/mutations';

describe('Create EKS cluster store mutations', () => {
  let state;

  beforeEach(() => {
    state = createState();
  });

  describe(`${types.REQUEST_REGIONS}`, () => {
    beforeEach(() => {
      mutations[types.REQUEST_REGIONS](state);
    });

    it('sets isLoadingRegions to true', () => {
      expect(state.isLoadingRegions).toBe(true);
    });

    it('sets loadingRegionsError to null', () => {
      expect(state.loadingRegionsError).toBe(null);
    });
  });

  describe(`${types.RECEIVE_REGIONS_SUCCESS}`, () => {
    const regions = [{ name: 'regions-1' }];

    beforeEach(() => {
      mutations[types.REQUEST_REGIONS](state);
      mutations[types.RECEIVE_REGIONS_SUCCESS](state, { regions });
    });

    it('sets isLoadingRegions to false', () => {
      expect(state.isLoadingRegions).toBe(false);
    });

    it('sets regions to the regions payload', () => {
      expect(state.regions).toBe(regions);
    });
  });

  describe(`${types.RECEIVE_REGIONS_ERROR}`, () => {
    const error = new Error('could not load error');

    beforeEach(() => {
      mutations[types.REQUEST_REGIONS](state);
      mutations[types.RECEIVE_REGIONS_ERROR](state, { error });
    });

    it('sets isLoadingRegions to false', () => {
      expect(state.isLoadingRegions).toBe(false);
    });

    it('sets loadingRegionsError to the error payload', () => {
      expect(state.loadingRegionsError).toBe(error);
    });
  });
});
