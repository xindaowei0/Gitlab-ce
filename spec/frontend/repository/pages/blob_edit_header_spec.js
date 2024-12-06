import { nextTick } from 'vue';
import MockAdapter from 'axios-mock-adapter';
import { GlButton } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import { visitUrl } from '~/lib/utils/url_utility';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CommitChangesModal from '~/repository/components/commit_changes_modal.vue';
import BlobEditHeader from '~/repository/pages/blob_edit_header.vue';
import { createAlert } from '~/alert';
import waitForPromises from 'helpers/wait_for_promises';
import { stubComponent } from 'helpers/stub_component';

jest.mock('~/alert');

jest.mock('lodash/uniqueId', () => {
  return jest.fn((input) => `${input}1`);
});

jest.mock('~/lib/utils/url_utility', () => ({
  visitUrl: jest.fn(),
  joinPaths: () => '/update',
  setUrlFragment: jest.fn(),
  getParameterByName: jest.fn(),
}));

describe('BlobEditHeader', () => {
  let wrapper;

  const content = 'some \r\n content \n';

  const mockEditor = {
    getFileContent: jest.fn().mockReturnValue(content),
    filepathFormMediator: { $filenameInput: { val: jest.fn().mockReturnValue('.gitignore') } },
  };

  const createWrapper = ({ action = 'edit' } = {}) => {
    return shallowMountExtended(BlobEditHeader, {
      provide: {
        action,
        editor: mockEditor,
        updatePath: '/update',
        cancelPath: '/cancel',
        originalBranch: 'main',
        targetBranch: 'feature',
        blobName: 'test.js',
        canPushCode: true,
        canPushToBranch: true,
        emptyRepo: false,
        branchAllowsCollaboration: false,
        lastCommitSha: '782426692977b2cedb4452ee6501a404410f9b00',
      },
      stubs: {
        CommitChangesModal: stubComponent(CommitChangesModal, {
          methods: {
            show: jest.fn(),
          },
        }),
      },
    });
  };

  beforeEach(() => {
    wrapper = createWrapper();
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  const findTitle = () => wrapper.find('h1');
  const findButtons = () => wrapper.findAllComponents(GlButton);
  const findCommitChangesModal = () => wrapper.findComponent(CommitChangesModal);
  const findCommitChangesButton = () => wrapper.findByTestId('blob-edit-header-commit-button');
  const findCancelButton = () => wrapper.findByTestId('blob-edit-header-cancel-button');

  describe('for edit blob', () => {
    it('renders title with two buttons', () => {
      expect(findTitle().text()).toBe('Edit file');
      const buttons = findButtons();
      expect(buttons).toHaveLength(2);
      expect(buttons.at(0).text()).toBe('Cancel');
      expect(buttons.at(1).text()).toBe('Commit changes');
    });

    it('opens commit changes modal with correct props', async () => {
      findCommitChangesButton().vm.$emit('click');
      await nextTick();
      expect(mockEditor.getFileContent).toHaveBeenCalled();
      expect(findCommitChangesModal().props()).toEqual({
        modalId: 'update-modal1',
        canPushCode: true,
        canPushToBranch: true,
        commitMessage: 'Edit test.js',
        originalBranch: 'main',
        targetBranch: 'feature',
        isUsingLfs: false,
        emptyRepo: false,
        branchAllowsCollaboration: false,
        handleFormSubmit: expect.any(Function),
      });
    });

    it('redirects on success', async () => {
      const mockFormData = new FormData();
      const mock = new MockAdapter(axios);
      mock.onPut('/update').reply(HTTP_STATUS_OK, { filePath: '/update/path' });

      findCommitChangesButton().vm.$emit('click');
      await nextTick();

      await wrapper.vm.handleBlobEdit(mockFormData);

      expect(mock.history.put).toHaveLength(1);
      const putData = JSON.parse(mock.history.put[0].data);
      expect(putData.file).toBe(content);
      expect(visitUrl).toHaveBeenCalledWith('/update/path');
    });

    it('creates alerts on failure', async () => {
      const mockFormData = new FormData();
      const mock = new MockAdapter(axios);
      mock.onPut('/update').timeout();

      await wrapper.vm.handleBlobEdit(mockFormData);
      await waitForPromises();

      expect(createAlert).toHaveBeenCalledWith({
        captureError: true,
        message: 'An error occurred editing the blob',
      });
    });

    describe('for create blob', () => {
      beforeEach(() => {
        wrapper = createWrapper({ action: 'create' });
      });

      it('renders title with two buttons', () => {
        expect(findTitle().text()).toBe('New file');
        const buttons = findButtons();
        expect(buttons).toHaveLength(2);
        expect(buttons.at(0).text()).toBe('Cancel');
        expect(buttons.at(1).text()).toBe('Commit changes');
      });

      it('opens commit changes modal with correct props', async () => {
        findCommitChangesButton().vm.$emit('click');
        await nextTick();
        expect(mockEditor.getFileContent).toHaveBeenCalled();
        expect(findCommitChangesModal().props()).toEqual({
          modalId: 'update-modal1',
          canPushCode: true,
          canPushToBranch: true,
          commitMessage: 'Add new file',
          originalBranch: 'main',
          targetBranch: 'feature',
          isUsingLfs: false,
          emptyRepo: false,
          branchAllowsCollaboration: false,
          handleFormSubmit: expect.any(Function),
        });
      });

      it('redirects on success', async () => {
        const mockFormData = new FormData();
        const mock = new MockAdapter(axios);
        mock.onPost('/update').reply(HTTP_STATUS_OK, { filePath: '/update/path' });

        findCommitChangesButton().vm.$emit('click');
        await nextTick();

        await wrapper.vm.handleBlobEdit(mockFormData);

        expect(mock.history.post).toHaveLength(1);
        const putData = JSON.parse(mock.history.post[0].data);
        expect(putData.content).toBe(content);
        expect(visitUrl).toHaveBeenCalledWith('/update/path');
      });

      it('creates alerts on failure', async () => {
        const mockFormData = new FormData();
        const mock = new MockAdapter(axios);
        mock.onPut('/update').timeout();

        await wrapper.vm.handleBlobEdit(mockFormData);
        await waitForPromises();

        expect(createAlert).toHaveBeenCalledWith({
          captureError: true,
          message: 'An error occurred creating the blob',
        });
      });
    });

    it('shows confirmation message on cancel button', () => {
      expect(findCancelButton().attributes('data-confirm')).toBe(
        'Leave edit mode? All unsaved changes will be lost.',
      );
    });
  });
});
