import { GlModal, GlFormTextarea, GlFormCheckbox, GlFormRadio, GlAlert } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { nextTick } from 'vue';
import axios from 'axios';
import MockAdapter from 'axios-mock-adapter';
import waitForPromises from 'helpers/wait_for_promises';
import { createAlert } from '~/alert';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import { visitUrl } from '~/lib/utils/url_utility';
import NewDirectoryModal from '~/repository/components/new_directory_modal.vue';

jest.mock('~/alert');
jest.mock('~/lib/utils/url_utility', () => ({
  visitUrl: jest.fn(),
}));

const initialProps = {
  modalTitle: 'Create new directory',
  modalId: 'modal-new-directory',
  commitMessage: 'Add new directory',
  targetBranch: 'some-target-branch',
  originalBranch: 'master',
  canPushCode: true,
  path: 'create_dir',
};

const defaultFormValue = {
  dirName: 'foo',
  originalBranch: initialProps.originalBranch,
  branchName: initialProps.targetBranch,
  commitMessage: initialProps.commitMessage,
  createNewMr: true,
};

describe('NewDirectoryModal', () => {
  let wrapper;
  let mock;

  const createComponent = (props = {}) => {
    wrapper = shallowMount(NewDirectoryModal, {
      propsData: {
        ...initialProps,
        ...props,
      },
      attrs: {
        static: true,
        visible: true,
      },
    });
  };

  const findModal = () => wrapper.findComponent(GlModal);
  const findDirName = () => wrapper.find('[name="dir_name"]');
  const findCommitMessage = () => wrapper.findComponent(GlFormTextarea);
  const findRadioGroup = () => wrapper.findAllComponents(GlFormRadio);
  const findCurrentBranchRadioOption = () => findRadioGroup().at(0);
  const findNewBranchRadioOption = () => findRadioGroup().at(1);
  const findBranchNameInput = () => wrapper.find('[name="branch_name"]');
  const findMrCheckbox = () => wrapper.findComponent(GlFormCheckbox);
  const findForkAlert = () => wrapper.findComponent(GlAlert);

  const fillForm = async (inputValue = {}) => {
    const { dirName = defaultFormValue.dirName, commitMessage = defaultFormValue.commitMessage } =
      inputValue;

    await findDirName().vm.$emit('input', dirName);
    await findCommitMessage().vm.$emit('input', commitMessage);
    await nextTick();
  };

  const submitForm = async () => {
    const mockEvent = { preventDefault: jest.fn() };
    findModal().vm.$emit('primary', mockEvent);
    await waitForPromises();
  };

  beforeEach(() => {
    createComponent();
  });

  describe('component rendering', () => {
    it('renders modal with correct title and controls', () => {
      const { modalTitle: title } = initialProps;

      expect(findModal().props()).toMatchObject({
        title,
        size: 'md',
        actionPrimary: {
          text: 'Create directory',
        },
        actionCancel: {
          text: 'Cancel',
        },
      });
    });

    it('renders form inputs with default values', () => {
      expect(findDirName().exists()).toBe(true);
      expect(findDirName().props('value')).toBe(undefined);
      expect(findCommitMessage().exists()).toBe(true);
      expect(findCommitMessage().props('value')).toContain('Add new directory');
      expect(findMrCheckbox().exists()).toBe(false);
    });

    it('shows branch options when canPushCode is true', () => {
      expect(findCurrentBranchRadioOption().exists()).toBe(true);
      expect(findNewBranchRadioOption().exists()).toBe(true);
      expect(findForkAlert().exists()).toBe(false);
    });

    it('hides branch options when canPushCode is false and shows fork alert', () => {
      createComponent({ canPushCode: false });
      expect(findRadioGroup().exists()).toBe(false);
      expect(findForkAlert().exists()).toBe(true);
    });
  });

  describe('form behavior', () => {
    it('disables submit button when form is incomplete', () => {
      expect(wrapper.vm.formCompleted).toBe(false);
      expect(findModal().props('actionPrimary').attributes.disabled).toBe(true);
    });

    it('enables submit button when form is complete', async () => {
      await fillForm({ dirName: 'test-dir', commitMessage: 'test commit' });
      expect(wrapper.vm.formCompleted).toBe(true);
      expect(findModal().props('actionPrimary').attributes.disabled).toBe(false);
    });

    it('renders input for new branch name when that radio button is selected', async () => {
      await findNewBranchRadioOption().vm.$emit('change');
      await nextTick();
      expect(findBranchNameInput().exists()).toBe(true);
    });

    it('renders checkbox for creating new MR that is selected by default', async () => {
      await findNewBranchRadioOption().vm.$emit('change');
      await nextTick();
      expect(findMrCheckbox().exists()).toBe(true);
      expect(findMrCheckbox().attributes('checked')).toBe('true');
    });

    it('updates target branch when createNewBranch is toggled', async () => {
      await findNewBranchRadioOption().vm.$emit('change');
      await nextTick();
      await findBranchNameInput().vm.$emit('input', 'new-branch');
      expect(wrapper.vm.target).toBe('');

      await fillForm({ dirName: '', commitMessage: '' });
      expect(wrapper.vm.target).toBe(initialProps.originalBranch);
    });
  });

  describe('form submission', () => {
    beforeEach(() => {
      mock = new MockAdapter(axios);
    });

    afterEach(() => {
      mock.restore();
    });

    describe('valid form', () => {
      it('passes the formData', async () => {
        const { dirName, branchName, commitMessage, originalBranch, createNewMr } =
          defaultFormValue;
        mock.onPost(initialProps.path).reply(HTTP_STATUS_OK, {});
        await fillForm();
        await submitForm();

        expect(mock.history.post[0].data.get('dir_name')).toEqual(dirName);
        expect(mock.history.post[0].data.get('branch_name')).toEqual(branchName);
        expect(mock.history.post[0].data.get('commit_message')).toEqual(commitMessage);
        expect(mock.history.post[0].data.get('original_branch')).toEqual(originalBranch);
        expect(mock.history.post[0].data.get('create_merge_request')).toEqual(String(createNewMr));
      });

      it('does not submit "create_merge_request" formData if createNewMr is not checked', async () => {
        mock.onPost(initialProps.path).reply(HTTP_STATUS_OK, {});
        await fillForm();
        await submitForm();
        expect(mock.history.post[0].data.get('create_merge_request')).toBeNull();
      });

      it('redirects to the new directory', async () => {
        const response = { filePath: 'new-dir-path' };
        mock.onPost(initialProps.path).reply(HTTP_STATUS_OK, response);

        await fillForm({ dirName: 'foo', commitMessage: 'foo' });
        await submitForm();

        expect(visitUrl).toHaveBeenCalledWith(response.filePath);
      });
    });

    describe('invalid form', () => {
      it('disables submit button', async () => {
        await fillForm({ dirName: '', commitMessage: '' });
        expect(findModal().props('actionPrimary').attributes.disabled).toBe(true);
      });

      it('creates an alert error', async () => {
        mock.onPost(initialProps.path).timeout();

        await fillForm({ dirName: 'foo', commitMessage: 'foo' });
        await submitForm();

        expect(createAlert).toHaveBeenCalledWith({
          message: NewDirectoryModal.i18n.ERROR_MESSAGE,
        });
      });
    });
  });
});
