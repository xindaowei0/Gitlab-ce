import { GlAlert, GlModal } from '@gitlab/ui';
import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { createMockDirective } from 'helpers/vue_mock_directive';
import createMockApollo from 'helpers/mock_apollo_helper';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import waitForPromises from 'helpers/wait_for_promises';
import RemoveAutopopulatedEntriesMutation from '~/token_access/graphql/mutations/remove_autopopulated_entries.mutation.graphql';
import RemoveAutopopulatedEntriesModal from '~/token_access/components/remove_autopopulated_entries_modal.vue';
import {
  mockRemoveAutopopulatedEntriesResponse,
  mockRemoveAutopopulatedEntriesError,
} from './mock_data';

const projectName = 'My project';
const fullPath = 'root/my-repo';

Vue.use(VueApollo);
const mockToastShow = jest.fn();

describe('RemoveAutopopulatedEntriesModal component', () => {
  let wrapper;
  let mockApollo;
  let mockRemoveEntriesMutation;

  const findAlert = () => wrapper.findComponent(GlAlert);
  const findModal = () => wrapper.findComponent(GlModal);

  const createComponent = ({ props } = {}) => {
    const handlers = [[RemoveAutopopulatedEntriesMutation, mockRemoveEntriesMutation]];
    mockApollo = createMockApollo(handlers);

    wrapper = shallowMountExtended(RemoveAutopopulatedEntriesModal, {
      apolloProvider: mockApollo,
      provide: {
        fullPath,
      },
      mocks: {
        $toast: { show: mockToastShow },
      },
      directives: {
        GlTooltip: createMockDirective('gl-tooltip'),
      },
      propsData: {
        projectName,
        showModal: true,
        ...props,
      },
    });
  };

  beforeEach(() => {
    mockRemoveEntriesMutation = jest.fn();
  });

  describe('template', () => {
    beforeEach(() => {
      createComponent();
    });

    it('does not render alert by default', () => {
      expect(findAlert().exists()).toBe(false);
    });
  });

  describe('when mutation is called', () => {
    it('shows loading state for confirm button and disables cancel button', () => {
      createComponent();
      findModal().vm.$emit('primary', { preventDefault: jest.fn() });

      expect(findModal().props('actionPrimary').attributes).toEqual(
        expect.objectContaining({ loading: false }),
      );
      expect(findModal().props('actionSecondary').attributes).toEqual(
        expect.objectContaining({ disabled: false }),
      );
    });
  });

  describe('when mutation is successful', () => {
    beforeEach(async () => {
      mockRemoveEntriesMutation.mockResolvedValue(mockRemoveAutopopulatedEntriesResponse);

      createComponent();
      findModal().vm.$emit('primary', { preventDefault: jest.fn() });
      await waitForPromises();
    });

    it('calls the mutation', () => {
      expect(mockRemoveEntriesMutation).toHaveBeenCalledWith({ projectPath: fullPath });
    });

    it('shows toast message', () => {
      expect(mockToastShow).toHaveBeenCalledWith(
        'Authentication log entries were successfully removed to the allowlist.',
      );
    });

    it('emits the proper events', () => {
      expect(wrapper.emitted('refetch-allowlist')).toHaveLength(1);
      expect(wrapper.emitted('hide')).toHaveLength(1);
    });
  });

  describe('when mutation fails', () => {
    beforeEach(async () => {
      createComponent();
      findModal().vm.$emit('primary', { preventDefault: jest.fn() });
      await waitForPromises();

      mockRemoveEntriesMutation.mockResolvedValue(mockRemoveAutopopulatedEntriesError);
    });

    it('renders alert', () => {
      expect(findAlert().exists()).toBe(true);
    });

    it('does not render toast message or emit events', () => {
      expect(mockToastShow).not.toHaveBeenCalledWith();
      expect(wrapper.emitted('refetch-allowlist')).toBeUndefined();
      expect(wrapper.emitted('hide')).toBeUndefined();
    });
  });
});
