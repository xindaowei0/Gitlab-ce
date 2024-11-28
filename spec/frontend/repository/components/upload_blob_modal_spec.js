import { shallowMount } from '@vue/test-utils';
import axios from 'axios';
import MockAdapter from 'axios-mock-adapter';
import { nextTick } from 'vue';
import FileIcon from '~/vue_shared/components/file_icon.vue';
import waitForPromises from 'helpers/wait_for_promises';
import { createAlert } from '~/alert';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import { visitUrl } from '~/lib/utils/url_utility';
import UploadBlobModal from '~/repository/components/upload_blob_modal.vue';
import UploadDropzone from '~/vue_shared/components/upload_dropzone/upload_dropzone.vue';
import CommitChangesModal from '~/repository/components/commit_changes_modal.vue';

jest.mock('~/alert');

jest.mock('~/lib/utils/url_utility', () => ({
  visitUrl: jest.fn(),
  joinPaths: () => '/new_upload',
  setUrlFragment: jest.fn(),
}));

const initialProps = {
  modalId: 'upload-blob',
  commitMessage: 'Upload New File',
  targetBranch: 'main',
  originalBranch: 'main',
  canPushCode: true,
  canPushToBranch: true,
  path: 'new_upload',
};

describe('UploadBlobModal', () => {
  let wrapper;
  let mock;

  const createComponent = (props) => {
    wrapper = shallowMount(UploadBlobModal, {
      propsData: {
        ...initialProps,
        ...props,
      },
      stubs: {
        CommitChangesModal,
      },
      mocks: {
        $route: {
          params: {
            path: '',
          },
        },
      },
    });
  };

  const findCommitChangesModal = () => wrapper.findComponent(CommitChangesModal);
  const findUploadDropzone = () => wrapper.findComponent(UploadDropzone);
  const primaryButtonDisabledProp = () => findCommitChangesModal().props('isPrimaryButtonDisabled');
  const findFileIcon = () => wrapper.findComponent(FileIcon);

  describe.each`
    canPushCode | canPushToBranch
    ${true}     | ${true}
    ${true}     | ${false}
    ${false}    | ${true}
  `(
    'canPushCode = $canPushCode, canPushToBranch = $canPushToBranch',
    ({ canPushCode, canPushToBranch }) => {
      beforeEach(async () => {
        createComponent({ canPushCode, canPushToBranch });
        await nextTick();
      });

      it('includes the upload dropzone', () => {
        expect(findUploadDropzone().exists()).toBe(true);
      });

      it('displays the disabled upload button', () => {
        expect(primaryButtonDisabledProp()).toBe(true);
      });

      describe('completed form', () => {
        beforeEach(() => {
          findUploadDropzone().vm.$emit(
            'change',
            new File(['http://file.com?format=jpg'], 'file.jpg'),
          );
        });

        it('enables the upload button when the form is completed', () => {
          expect(primaryButtonDisabledProp()).toBe(false);
        });

        describe('successful response', () => {
          beforeEach(async () => {
            const mockFormData = new FormData();
            mock = new MockAdapter(axios);
            mock.onPost(initialProps.path).reply(HTTP_STATUS_OK, { filePath: 'blah' });

            await wrapper.vm.submitForm(mockFormData);
            await waitForPromises();
          });

          it('displays the correct file type icon', () => {
            expect(findFileIcon().props('fileName')).toBe('file.jpg');
          });

          it('redirects to the uploaded file', () => {
            expect(visitUrl).toHaveBeenCalledWith('blah');
          });

          afterEach(() => {
            mock.restore();
          });
        });

        describe('error response', () => {
          beforeEach(async () => {
            const mockFormData = new FormData();
            mock = new MockAdapter(axios);
            mock.onPost(initialProps.path).timeout();

            await wrapper.vm.submitForm(mockFormData);
          });

          it('creates an alert error', () => {
            expect(createAlert).toHaveBeenCalledWith({
              message: 'Error uploading file. Please try again.',
            });
          });

          afterEach(() => {
            mock.restore();
          });
        });
      });
    },
  );

  describe('blob file submission type', () => {
    const submitRequest = async () => {
      const mockFormData = new FormData();
      mock = new MockAdapter(axios);

      await wrapper.vm.submitForm(mockFormData);
      await waitForPromises();
    };

    describe('upload blob file', () => {
      beforeEach(() => {
        createComponent();
      });

      it('makes a POST request', async () => {
        await submitRequest();

        expect(mock.history.put).toHaveLength(0);
        expect(mock.history.post).toHaveLength(1);
      });
    });

    describe('replace blob file', () => {
      const replacePath = 'replace-path';

      beforeEach(() => {
        createComponent({
          replacePath,
        });
      });

      it('makes a PUT request', async () => {
        await submitRequest();

        expect(mock.history.put).toHaveLength(1);
        expect(mock.history.post).toHaveLength(0);
        expect(mock.history.put[0].url).toBe(replacePath);
      });
    });
  });
});
